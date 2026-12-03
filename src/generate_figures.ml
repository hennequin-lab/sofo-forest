(*---------------------------------------------------------------------------
  Copyright (c) 2026 The SOFO authors. All rights reserved.
  SPDX-License-Identifier: ISC
  ---------------------------------------------------------------------------*)

(* Hugin figures and the Lorenz RNN experiments for the sofo-forest vault.

   Everything here is generated from source: the Lorenz data is integrated by
   the RK4 below, the two training runs use the same objective, and every
   figure is drawn from the tensors those runs produce. No array is read from
   disk, so `dune exec ./generate_figures.exe -- -d ../figures -dev amd`
   regenerates the whole gallery on an AMD GPU (omit `-dev` for CPU host). *)

open Base
open Nx

(* ── device selection (mirrors murder/packages/sofo/example/lorenz.ml) ───── *)

let device, kernels, device_label =
  match Cmdargs.get_string "-dev" with
  | Some "amd" | Some "AMD" ->
    let gpu = Rig.open_ (Rig_amd_amdgpu.gpu 0) |> Stdlib.Result.get_ok in
    let kernels =
      if Nx_amd.computes_on gpu then Some (module Nx_amd : Nx_kernel.S) else None
    in
    gpu, kernels, "AMD GPU"
  | _ -> Rig.host, None, "host"

module D = (val Nx.devices ?kernels [ device ])

let placement = D.on

(* ── utilities ───────────────────────────────────────────────────────────── *)

let out_dir =
  match Cmdargs.get_string "-d" with
  | Some d -> d
  | None -> "../figures"

let out file = Stdlib.Filename.concat out_dir file
let scalar x = Nx.scalar Nx.float64 x

let color hex =
  match Hugin.Color.of_hex hex with
  | Ok c -> c
  | Error e -> failwith e

let ink = Hugin.Color.black
let grey = color "#8a8f98"
let light = color "#d9dde3"
let blue = color "#2f6fbe"
let orange = color "#d1792a"
let green = color "#3f8f5f"
let dark_ink = Hugin.Color.v 0.10 0.10 0.12

let fig_theme =
  Hugin.Theme.v
    ~size:10.
    ~paper:Hugin.Color.transparent
    ~ink:Hugin.Color.black
    ()

(* The vault inlines the SVG and paints it with the page's ink, so black is
   rewritten to `currentColor`. *)
let postprocess_svg path =
  let raw = Stdlib.In_channel.with_open_bin path Stdlib.In_channel.input_all in
  let buf = Buffer.create (String.length raw) in
  let n = String.length raw in
  let starts_at i prefix =
    let lp = String.length prefix in
    i + lp <= n && String.equal (String.sub raw ~pos:i ~len:lp) prefix
  in
  let rec loop i =
    if i >= n
    then ()
    else if starts_at i "fill=\"#000000\""
    then (
      Buffer.add_string buf "fill=\"currentColor\"";
      loop (i + 14))
    else if starts_at i "stroke=\"#000000\""
    then (
      Buffer.add_string buf "stroke=\"currentColor\"";
      loop (i + 16))
    else (
      Buffer.add_char buf raw.[i];
      loop (i + 1))
  in
  loop 0;
  Stdlib.Out_channel.with_open_bin path (fun oc ->
    Stdlib.Out_channel.output_string oc (Buffer.contents buf))

let warnings = ref 0

let save_fig ~w ~h file fig =
  let path = out file in
  Hugin.save
    ~theme:fig_theme
    ~size:(Hugin.Size.figure w h)
    ~warn:(fun w ->
      Int.incr warnings;
      Stdio.eprintf "warning: %s\n%!" (Stdlib.Format.asprintf "%a" Hugin.pp_warning w))
    path
    fig;
  if String.is_suffix file ~suffix:".svg" then postprocess_svg path;
  Stdio.printf "wrote %s\n%!" path

let title = Hugin.title
let solid c = Hugin.const c
let lin ?(name = "x") () = Hugin.Scale.linear ~name ~nice:false ()
let lg ?(name = "y") () = Hugin.Scale.log ~name ()
let dim_band ?(name = "band") ?title labels k =
  Hugin.dim ~scale:(Hugin.Scale.band ~name ()) ?title ~labels k

(* ── the Lorenz data, RK4 in plain OCaml ─────────────────────────────────── *)

let sigma = 10.
let rho = 28.
let beta = 8. /. 3.

let lorenz_step (x, y, z) dt =
  let f (x, y, z) =
    (sigma *. (y -. x), (x *. (rho -. z)) -. y, (x *. y) -. (beta *. z))
  in
  let ax, ay, az = f (x, y, z) in
  let bx, by, bz =
    f (x +. (0.5 *. dt *. ax), y +. (0.5 *. dt *. ay), z +. (0.5 *. dt *. az))
  in
  let cx, cy, cz =
    f (x +. (0.5 *. dt *. bx), y +. (0.5 *. dt *. by), z +. (0.5 *. dt *. bz))
  in
  let dx, dy, dz = f (x +. (dt *. cx), y +. (dt *. cy), z +. (dt *. cz)) in
  let k = dt /. 6. in
  ( x +. (k *. (ax +. (2. *. bx) +. (2. *. cx) +. dx))
  , y +. (k *. (ay +. (2. *. by) +. (2. *. cy) +. dy))
  , z +. (k *. (az +. (2. *. bz) +. (2. *. cz) +. dz)) )

(* [make_data] cuts one long run into [total_bs] consecutive snippets of
   [horizon] states, shuffles them, and standardizes each coordinate — the
   task of `classic-attractors`' `Lorenz.snippets`, spelled out here so the
   figures need no extra dependency. *)
let make_data ~total_bs ~horizon ~dt ~discard ~seed =
  let total = discard + (horizon * total_bs) in
  let xs = Array.create ~len:total 0.
  and ys = Array.create ~len:total 0.
  and zs = Array.create ~len:total 0. in
  let x = ref 1. and y = ref 1. and z = ref 1. in
  for i = 0 to total - 1 do
    let x', y', z' = lorenz_step (!x, !y, !z) dt in
    x := x';
    y := y';
    z := z';
    xs.(i) <- x';
    ys.(i) <- y';
    zs.(i) <- z'
  done;
  let chunks =
    Array.init total_bs ~f:(fun c ->
      Array.init horizon ~f:(fun t ->
        let i = discard + (c * horizon) + t in
        [| xs.(i); ys.(i); zs.(i) |]))
  in
  let rng = Stdlib.Random.State.make [| seed |] in
  let perm = Array.init total_bs ~f:Fn.id in
  for i = total_bs - 1 downto 1 do
    let j = Stdlib.Random.State.int rng (i + 1) in
    let tmp = perm.(i) in
    perm.(i) <- perm.(j);
    perm.(j) <- tmp
  done;
  let n = total_bs * horizon in
  let mean = Array.create ~len:3 0. in
  Array.iter chunks ~f:(fun c ->
    Array.iter c ~f:(fun row ->
      for d = 0 to 2 do
        mean.(d) <- mean.(d) +. row.(d)
      done));
  for d = 0 to 2 do
    mean.(d) <- mean.(d) /. Float.of_int n
  done;
  let var = Array.create ~len:3 0. in
  Array.iter chunks ~f:(fun c ->
    Array.iter c ~f:(fun row ->
      for d = 0 to 2 do
        let e = row.(d) -. mean.(d) in
        var.(d) <- var.(d) +. (e *. e)
      done));
  let std = Array.map var ~f:(fun v -> Float.sqrt (v /. Float.of_int n)) in
  let data = Array.create ~len:(total_bs * horizon * 3) 0. in
  Array.iteri chunks ~f:(fun ci c ->
    Array.iteri c ~f:(fun ti row ->
      for d = 0 to 2 do
        data.(((ci * horizon) + ti) * 3 + d) <- (row.(d) -. mean.(d)) /. std.(d)
      done));
  let by = Array.create ~len:(horizon * total_bs * 3) 0. in
  for c = 0 to total_bs - 1 do
    for t = 0 to horizon - 1 do
      for d = 0 to 2 do
        by.(((t * total_bs) + c) * 3 + d) <-
          data.(((perm.(c) * horizon) + t) * 3 + d)
      done
    done
  done;
  create float32 [| horizon; total_bs; 3 |] by

(* ── the model ───────────────────────────────────────────────────────────── *)

let horizon = 32
let total_bs = 4000
let bs = 256
let d, d_hidden = 3, 400
let k = 128
let params_count = (d_hidden * d) + ((d + 1) * d_hidden) + (d * d)

let trajs = make_data ~total_bs ~horizon ~dt:0.01 ~discard:1000 ~seed:42

let minibatch key n =
  let indices = Rng.permutation ~key total_bs |> slice [ R (0, n) ] in
  let x0 = take ~axis:0 indices (slice [ I 0 ] trajs) in
  let xT = take ~axis:0 indices (slice [ I (horizon - 1) ] trajs) in
  place placement x0, place placement xT

let relu x =
  let zero = scalar_like x 0. in
  where Infix.(x <= zero) zero x

module Model = struct
  module P = struct
    type (_, 'd) t =
      { w : 'd float32_t
      ; c : 'd float32_t
      ; a : 'd float32_t
      }
    [@@deriving ptree]
  end

  let ptree : ((D.d float32_t, D.d) P.t, D.d) Nx.Ptree.t =
    Nx.Ptree.instantiate (module P)

  let init ~d ~d_hidden ~key =
    let open Nx.Infix in
    let w =
      Rng.normal ~key:(Rng.fold_in key 0) float32 [| d_hidden; d |]
      *$ Float.(0.1 / sqrt (of_int d_hidden))
    in
    let c =
      Rng.normal ~key:(Rng.fold_in key 1) float32 [| Int.(d + 1); d_hidden |]
      /$ Float.(sqrt (of_int Int.(d + 1)))
    in
    let a = eye float32 d in
    P.{ w; c; a }

  let step (theta : _ P.t) x =
    let open Nx.Infix in
    let bs = dim 0 x in
    (x *@ theta.a)
    + (relu
         (concatenate
            ~axis:1
            [ x; ones_at (beside x) float32 [| bs; 1 |] ]
          *@ theta.c)
       *@ theta.w)

  let forward ~horizon (theta : _ P.t) x0 =
    Rune.scan
      Ptree.tensor
      Ptree.tensor
      Ptree.unit
      (fun x _t -> step theta x, ())
      ~init:x0
      (zeros_at (beside x0) float32 [| horizon - 1 |])
    |> fst

  (* Every state after [x0], for the rollout figure. *)
  let rollout ~horizon (theta : _ P.t) x0 =
    let _, zs =
      Rune.scan
        Ptree.tensor
        Ptree.tensor
        Ptree.tensor
        (fun x _t ->
          let x' = step theta x in
          x', x')
        ~init:x0
        (zeros_at (beside x0) float32 [| horizon - 1 |])
    in
    zs
end

let data_ptree = Ptree.(pair tensor tensor)

let objective params (x0, xf) =
  let pred = Model.forward ~horizon params x0 in
  Sofo.mse ~w:(scalar_like pred Float.(1. /. of_int horizon)) ~target:xf pred

let params0 =
  Model.init ~d ~d_hidden ~key:(Rng.key 42)
  |> Nx.Ptree.place (module Model.P) placement

let val_data = minibatch (Rng.key 12345) 1024

let validate_jit =
  Rune.jit
    Ptree.(Model.ptree @-> data_ptree @-> returns tensor)
    objective

let validate params = item [] (validate_jit params val_data)

(* ── training runs ───────────────────────────────────────────────────────── *)

type point =
  { iter : int
  ; train : float
  ; valid : float
  ; time : float
  }

type run =
  { name : string
  ; points : point list (* in iteration order *)
  ; params : (D.d float32_t, D.d) Model.P.t
  }

let is_gpu = not (String.equal device_label "host")

(* One compiled SOFO loop, the shape of `example/lorenz.ml`: a replay of one
   sketch program per step, an eager k×k solve, a compiled shift. Warmup runs
   before the stopwatch so compilation is reported separately, and validation
   / spectrum snapshots are excluded from training wall-clock time. *)
let sofo_run ~iters ~lr ~damping ~spectra_at =
  let sketch_step =
    if is_gpu
    then
      Sofo.Optim.sketch_jit
        ~beam:2
        ~parallel:8
        ~k
        placement
        Model.ptree
        data_ptree
        objective
    else
      Sofo.Optim.sketch_jit ~k placement Model.ptree data_ptree objective
  in
  let update_step = Sofo.Optim.update_jit placement Model.ptree in
  let state = ref (Sofo.Optim.init ~key:(Rng.fold_in (Rng.key 1985) 0) ()) in
  let params = ref params0 in
  (* Warm up JIT compilation and GPU clocks before timing. *)
  let t_compile = Unix.gettimeofday () in
  let () =
    let data = minibatch (Rng.fold_in (Rng.key 1985) 999999) bs in
    let p_w = ref !params in
    let st_w = ref !state in
    for _ = 1 to 20 do
      let sk = sketch_step ~key:!st_w.Sofo.Optim.key ~aux:data !p_w in
      let p', st' = update_step ~lr ~damping !st_w !p_w sk in
      p_w := p';
      st_w := st'
    done;
    ignore (item [ 0; 0 ] !p_w.a)
  in
  Stdio.printf "  sofo compile+warmup: %.2f s\n%!" (Unix.gettimeofday () -. t_compile);
  let points = ref [] in
  let spectra = ref [] in
  let whitened_spectrum params =
    let dirs =
      Sofo.Optim.directions
        Model.ptree
        ~key:(Rng.place placement (Rng.fold_in (Rng.key 777) !state.Sofo.Optim.step))
        ~k
        params
    in
    let sk =
      Sofo.sketch Model.ptree (fun p -> objective p val_data) params dirs
    in
    let g = Sofo.Optim.gram Model.ptree ~k:sk.k sk.dirs in
    let w, u = eigh float64 g in
    let s = abs w in
    let q = Infix.(u * reshape [| 1; sk.k |] (rsqrt s) *@ transpose u) in
    let ggn = Infix.(q *@ (sk.ggn *@ transpose q)) in
    let w2, _ = eigh float64 ggn in
    to_array (abs w2)
  in
  if List.mem spectra_at 0 ~equal:Int.equal
  then spectra := (0, whitened_spectrum !params) :: !spectra;
  let elapsed = ref 0. in
  let block_start = ref (Unix.gettimeofday ()) in
  for i = 1 to iters do
    let key_data = Rng.fold_in (Rng.fold_in (Rng.key 1985) 1) !state.Sofo.Optim.step in
    let data = minibatch key_data bs in
    let sk = sketch_step ~key:!state.Sofo.Optim.key ~aux:data !params in
    let params', state' = update_step ~lr ~damping !state !params sk in
    params := params';
    state := state';
    if i % 10 = 0
    then (
      (* Sync device queue by reading loss and updated parameter element. *)
      let train_loss = item [] sk.Sofo.Optim.loss in
      ignore (item [ 0; 0 ] !params.a);
      elapsed := !elapsed +. (Unix.gettimeofday () -. !block_start);
      let val_loss = validate !params in
      if List.mem [ 10; 50; 100; 200; 400; 600 ] i ~equal:Int.equal
      then
        Stdio.printf
          "  sofo %d: train %.4g, val %.4g, %.2f s\n%!"
          i
          train_loss
          val_loss
          !elapsed;
      points :=
        { iter = i
        ; train = train_loss
        ; valid = val_loss
        ; time = !elapsed
        }
        :: !points;
      if List.mem spectra_at i ~equal:Int.equal
      then spectra := (i, whitened_spectrum !params) :: !spectra;
      block_start := Unix.gettimeofday ())
  done;
  { name = "SOFO"; points = List.rev !points; params = !params }, List.rev !spectra

let adam_run ~iters ~lr ~name =
  let astate = Vega.adam_ptree Model.ptree in
  let body params data st =
    let loss, grads =
      Rune.value_and_grad Model.ptree (fun p -> objective p data) params
    in
    let params, st =
      Vega.adam_step
        Model.ptree
        ~lr:(fun _ -> scalar_like params.a lr)
        st
        ~params
        ~grads
    in
    params, (loss, st)
  in
  let sig_ =
    Ptree.(
      Model.ptree @-> data_ptree @-> astate
      @-> returns (pair Model.ptree (pair tensor astate)))
  in
  let step =
    if is_gpu
    then Rune.jit ~beam:2 ~parallel:8 sig_ body
    else Rune.jit sig_ body
  in
  let params = ref params0 in
  let st = ref (Vega.adam_init Model.ptree params0) in
  (* Warm up JIT compilation and GPU clocks before timing. *)
  let t_compile = Unix.gettimeofday () in
  let () =
    let data = minibatch (Rng.fold_in (Rng.key 777) 999999) bs in
    let p_w = ref !params in
    let st_w = ref !st in
    for _ = 1 to 20 do
      let p', (_, st') = step !p_w data !st_w in
      p_w := p';
      st_w := st'
    done;
    ignore (item [ 0; 0 ] !p_w.a)
  in
  Stdio.printf "  adam compile+warmup: %.2f s\n%!" (Unix.gettimeofday () -. t_compile);
  let points = ref [] in
  let elapsed = ref 0. in
  let block_start = ref (Unix.gettimeofday ()) in
  for i = 1 to iters do
    let key_data = Rng.fold_in (Rng.key 777) i in
    let data = minibatch key_data bs in
    let params', (loss, st') = step !params data !st in
    params := params';
    st := st';
    if i % 10 = 0
    then (
      let train_loss = item [] loss in
      ignore (item [ 0; 0 ] !params.a);
      elapsed := !elapsed +. (Unix.gettimeofday () -. !block_start);
      let val_loss = validate !params in
      if List.mem [ 100; 500; 1000; 2000; 5000; 8000 ] i ~equal:Int.equal
      then
        Stdio.printf
          "  adam %d: train %.4g, val %.4g, %.2f s\n%!"
          i
          train_loss
          val_loss
          !elapsed;
      points :=
        { iter = i
        ; train = train_loss
        ; valid = val_loss
        ; time = !elapsed
        }
        :: !points;
      block_start := Unix.gettimeofday ())
  done;
  { name; points = List.rev !points; params = !params }

let row x = Nx.reshape [| 1; Nx.dim 0 x |] x

let floats_of f pts =
  Nx.create Nx.float64 [| List.length pts |] (Array.of_list (List.map pts ~f))

(* ── Figure 1: the attractor and one training snippet ────────────────────── *)

let figure_attractor () =
  let discard = 1000 in
  let n = 12_000 in
  let xs = Array.create ~len:n 0.
  and zs = Array.create ~len:n 0. in
  let x = ref 1. and y = ref 1. and z = ref 1. in
  for _ = 0 to discard - 1 do
    let x', y', z' = lorenz_step (!x, !y, !z) 0.01 in
    x := x';
    y := y';
    z := z'
  done;
  for i = 0 to n - 1 do
    let x', y', z' = lorenz_step (!x, !y, !z) 0.01 in
    x := x';
    y := y';
    z := z';
    xs.(i) <- x';
    zs.(i) <- z'
  done;
  let xs = Nx.create Nx.float64 [| n |] xs
  and zs = Nx.create Nx.float64 [| n |] zs in
  let snippet = Nx.slice [ Nx.A; Nx.R (0, horizon) ] (Nx.stack ~axis:0 [ xs; zs ]) in
  let sx = Nx.slice [ Nx.I 0 ] snippet and sz = Nx.slice [ Nx.I 1 ] snippet in
  let a =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~title:"x" xs)
          ~y:(Hugin.num ~title:"z" zs)
          ~stroke:(solid light)
          ~width:(solid 0.6)
          ()
      ; Hugin.line
          ~x:(Hugin.num sx)
          ~y:(Hugin.num sz)
          ~stroke:(solid blue)
          ~width:(solid 2.0)
          ()
      ; Hugin.dot
          ~x:(Hugin.num (Nx.slice [ Nx.I 0 ] sx))
          ~y:(Hugin.num (Nx.slice [ Nx.I 0 ] sz))
          ~fill:(solid blue)
          ~size:(solid 24.)
          ()
      ; Hugin.dot
          ~x:(Hugin.num (Nx.slice [ Nx.I (horizon - 1) ] sx))
          ~y:(Hugin.num (Nx.slice [ Nx.I (horizon - 1) ] sz))
          ~fill:(solid orange)
          ~size:(solid 24.)
          ()
      ; Hugin.axis ~grid:false "x"
      ; Hugin.axis ~grid:false "y"
      ; Hugin.frame ()
      ]
    |> Hugin.coord (Hugin.Coord.cartesian ~aspect:1. ())
    |> title "(a) The Lorenz attractor, x–z plane"
  in
  (* (b) the snippet's three coordinates against the step. *)
  let idx = Nx.arange_f Nx.float64 0. (Float.of_int horizon) 1. in
  let snip = Nx.transpose (Nx.slice [ Nx.A; Nx.I 0 ] trajs) in
  let b =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~title:"step" (Nx.reshape [| 1; horizon |] idx))
          ~y:(Hugin.num ~title:"state (standardized)" snip)
          ~stroke:(dim_band ~name:"coord" [| "x"; "y"; "z" |] 0)
          ~width:(solid 1.1)
          ()
      ; Hugin.axis ~grid:false "x"
      ; Hugin.axis ~grid:false "y"
      ; Hugin.legend ~side:(`Inside `Top_right) "coord"
      ]
    |> title "(b) One 32-state snippet"
  in
  save_fig ~w:620. ~h:350. "lorenz-attractor.svg" (Hugin.grid [ [ a; b ] ])

(* ── Figure 2: SOFO and Adam against iterations and wall-clock ───────────── *)

let figure_comparison sofo adam =
  let loss_of pts = floats_of (fun p -> p.valid) pts in
  let iters_of pts = floats_of (fun p -> Float.of_int p.iter) pts in
  let time_of pts = floats_of (fun p -> p.time) pts in
  let method_name = [| "SOFO (k = 128)"; "Adam (lr = 1e-3)" |] in
  let method_scale = Hugin.Scale.band ~name:"method" () in
  let line ?x_scale ~title_x ~code x ys =
    let n = Nx.dim 0 ys in
    let cat =
      Hugin.cat
        ~scale:method_scale
        ~labels:method_name
        (Nx.full Nx.int32 [| n |] (Stdlib.Int32.of_int code))
    in
    Hugin.line
      ~x:(Hugin.num ?scale:x_scale ~title:title_x (row x))
      ~y:(Hugin.num ~scale:(lg ~name:"loss" ()) ~title:"validation loss" ys)
      ~stroke:cat
      ~width:(solid 1.2)
      ()
  in
  let a =
    let iter_scale = lg ~name:"iter" () in
    Hugin.layer
      [ line ~x_scale:iter_scale ~title_x:"iteration" ~code:0 (iters_of sofo.points) (loss_of sofo.points)
      ; line ~x_scale:iter_scale ~title_x:"iteration" ~code:1 (iters_of adam.points) (loss_of adam.points)
      ; Hugin.axis ~grid:true "iter"
      ; Hugin.axis ~grid:true "loss"
      ]
    |> title "(a) Every iteration"
  in
  let b =
    Hugin.layer
      [ line ~title_x:"wall-clock time (s)" ~code:0 (time_of sofo.points) (loss_of sofo.points)
      ; line ~title_x:"wall-clock time (s)" ~code:1 (time_of adam.points) (loss_of adam.points)
      ; Hugin.axis ~grid:true "x"
      ; Hugin.axis ~grid:true "loss"
      ; Hugin.legend ~side:(`Inside `Top_right) "method"
      ]
    |> title (Printf.sprintf "(b) Every second (%s)" device_label)
  in
  save_fig ~w:660. ~h:270. "sofo-vs-adam.svg" (Hugin.grid [ [ a; b ] ])

(* ── Figure 3: open-loop rollouts ────────────────────────────────────────── *)

let figure_rollouts sofo adam =
  let n_test = 256 in
  let idx =
    Nx.arange Nx.int64 (total_bs - n_test) total_bs 1
  in
  let x0 = take ~axis:0 idx (slice [ I 0 ] trajs) |> place placement in
  let teacher = take ~axis:1 idx trajs in
  let teacher_roll = Nx.slice [ Nx.R (1, horizon) ] teacher in
  let ys_sofo = Model.rollout ~horizon sofo.params x0 |> place Nx.Host.on in
  let ys_adam = Model.rollout ~horizon adam.params x0 |> place Nx.Host.on in
  let states = Nx.stack ~axis:0 [ teacher_roll; ys_sofo; ys_adam ] in
  let steps = Nx.arange_f Nx.float64 1. (Float.of_int horizon) 1. in
  let labels = [| "teacher"; "SOFO"; "Adam" |] in
  let coord_labels = [| "x"; "y"; "z" |] in
  let panel c =
    let ys = Nx.slice [ Nx.A; Nx.A; Nx.I 0; Nx.I c ] states in
    Hugin.layer
      ([ Hugin.line
           ~x:(Hugin.num ~title:"step" (row steps))
           ~y:(Hugin.num ~title:coord_labels.(c) ys)
           ~stroke:(dim_band ~name:"model" labels 0)
           ~dash:(dim_band ~name:"model" labels 0)
           ~width:(solid 1.1)
           ()
       ; Hugin.axis ~grid:false "x"
       ; Hugin.axis ~grid:false "y"
       ]
       @ if c = 2 then [ Hugin.legend ~side:(`Inside `Top_right) "model" ] else [])
    |> title (Printf.sprintf "(%c) %s" (Stdlib.Char.chr (97 + c)) coord_labels.(c))
  in
  let top = List.init 3 ~f:panel in
  let err ys =
    let e = Infix.(square (ys - teacher_roll)) in
    mean ~axes:[ 1; 2 ] e
  in
  let curves = Nx.stack ~axis:0 [ err ys_sofo; err ys_adam ] in
  let d =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~title:"rollout step" (row steps))
          ~y:
            (Hugin.num
               ~scale:(lg ~name:"mse" ())
               ~title:"mean squared error"
               curves)
          ~stroke:(dim_band ~name:"method" [| "SOFO"; "Adam" |] 0)
          ~dash:(dim_band ~name:"method" [| "SOFO"; "Adam" |] 0)
          ~width:(solid 1.2)
          ()
      ; Hugin.axis ~grid:true "x"
      ; Hugin.axis ~grid:true "mse"
      ; Hugin.legend ~side:(`Inside `Top_left) "method"
      ]
    |> title "(d) Error against the horizon"
  in
  save_fig
    ~w:700. ~h:400.
    "lorenz-rollouts.svg"
    (Hugin.grid ~heights:[ 1.; 1. ] [ top; [ Hugin.span ~cols:3 d ] ])

(* ── Figure 4: curvature spectra ─────────────────────────────────────────── *)

let figure_curvature spectra =
  let labels =
    Array.of_list
      (List.map spectra ~f:(fun (i, _) -> Printf.sprintf "step %d" i))
  in
  let n = Array.length (snd (List.hd_exn spectra)) in
  let idx = Nx.arange_f Nx.float64 1. (Float.of_int (n + 1)) 1. in
  let curves =
    Nx.stack
      ~axis:0
      (List.map spectra ~f:(fun (_, s) ->
         let s = Array.copy s in
         Array.sort s ~compare:Float.descending;
         Nx.create Nx.float64 [| n |] s))
  in
  let a =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~scale:(lg ~name:"mode" ()) ~title:"mode index" (row idx))
          ~y:
            (Hugin.num
               ~scale:(lg ~name:"eig" ())
               ~title:"eigenvalue"
               curves)
          ~stroke:(dim_band ~name:"snapshot" labels 0)
          ~width:(solid 1.1)
          ()
      ; Hugin.axis ~grid:true "mode"
      ; Hugin.axis ~grid:true "eig"
      ; Hugin.legend ~side:(`Inside `Top_right) "snapshot"
      ]
    |> title "(a) The whitened sketched GGN"
  in
  let steps =
    List.map spectra ~f:(fun (i, _) -> Float.of_int i) |> Array.of_list
  in
  let smax =
    Array.of_list
      (List.map spectra ~f:(fun (_, s) -> Array.fold s ~init:0. ~f:Float.max))
  in
  let smin =
    Array.of_list
      (List.map spectra ~f:(fun (_, s) ->
         Array.fold s ~init:Float.infinity ~f:Float.min))
  in
  let extrema =
    Nx.stack
      ~axis:0
      [ Nx.create Nx.float64 [| List.length spectra |] smax
      ; Nx.create Nx.float64 [| List.length spectra |] smin
      ]
  in
  let gamma_final = 1e-5 *. smax.(Array.length smax - 1) in
  let b =
    Hugin.layer
      [ Hugin.line
          ~x:
            (Hugin.num
               ~title:"iteration"
               (row (Nx.create Nx.float64 [| List.length spectra |] steps)))
          ~y:
            (Hugin.num
               ~scale:(lg ~name:"sv" ())
               ~title:"eigenvalue"
               extrema)
          ~stroke:(dim_band ~name:"extremum" [| "s_max"; "s_min" |] 0)
          ~dash:
            (dim_band ~name:"extremum" [| "s_max"; "s_min" |] 0)
          ~width:(solid 1.1)
          ()
      ; Hugin.rule
          ~y:(Hugin.num ~scale:(lg ~name:"sv" ()) (Nx.create Nx.float64 [| 1 |] [| gamma_final |]))
          ~stroke:(solid grey)
          ~dash:(solid Hugin.Dash.dotted)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| 360. |])
          ~y:(Hugin.num ~scale:(lg ~name:"sv" ()) (Nx.create Nx.float64 [| 1 |] [| gamma_final *. 2.2 |]))
          ~text:(Hugin.const (Hugin.Text.v "damping γ = 10⁻⁵ s_max"))
          ~fill:(solid grey)
          ()
      ; Hugin.axis ~grid:true "x"
      ; Hugin.axis ~grid:true "sv"
      ; Hugin.legend ~side:(`Inside `Top_right) "extremum"
      ]
    |> title "(b) The ends of the spectrum"
  in
  save_fig ~w:660. ~h:280. "lorenz-curvature.svg" (Hugin.grid [ [ a; b ] ])

(* ── Figure 5: the second-order model along the step ─────────────────────── *)

let figure_model params =
  let dirs =
    Sofo.Optim.directions
      Model.ptree
      ~key:(Rng.place placement (Rng.key 2024))
      ~k
      params
  in
  let sk =
    Sofo.sketch Model.ptree (fun p -> objective p val_data) params dirs
  in
  let g = Sofo.Optim.gram Model.ptree ~k:sk.k sk.dirs in
  let z =
    Sofo.Optim.coordinates
      ~gram:g
      ~damping:(`Relative_from_top 1e-5)
      sk.ggn
      sk.c
  in
  let c0 = item [] sk.loss in
  let cz = item [] (sum Infix.(sk.c * z)) in
  let zgz = item [] (sum Infix.(z * (sk.ggn *@ z))) in
  let eps = Array.init 61 ~f:(fun i -> -0.25 +. (1.75 *. Float.of_int i /. 60.)) in
  let d = Sofo.Optim.apply Model.ptree ~k:sk.k sk.dirs z in
  let actual =
    Array.map eps ~f:(fun e ->
      let p' =
        Nx.Ptree.map2 Model.ptree
          (fun _ p d -> Infix.(p - (d *$ Nx.Dtype.of_float (Nx.dtype d) e)))
          params
          d
      in
      item [] (objective p' val_data))
  in
  let model =
    Array.map eps ~f:(fun e -> c0 -. (e *. cz) +. (0.5 *. e *. e *. zgz))
  in
  let ex = Nx.create Nx.float64 [| Array.length eps |] eps in
  let ya = Nx.create Nx.float64 [| Array.length eps |] actual in
  let ym = Nx.create Nx.float64 [| Array.length eps |] model in
  let floor_ = 1e-12 in
  let curves = Nx.stack ~axis:0 [ ya; Nx.maximum_s ym floor_ ] in
  let model_labels = [| "actual"; "quadratic model" |] in
  let a =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~title:"step multiplier ε" (row ex))
          ~y:(Hugin.num ~scale:(lg ~name:"loss1" ()) ~title:"loss" curves)
          ~stroke:(dim_band ~name:"curve" model_labels 0)
          ~dash:(dim_band ~name:"curve" model_labels 0)
          ~width:(solid 1.2)
          ()
      ; Hugin.rule ~x:(Hugin.floats [| 1. |]) ~dash:(solid Hugin.Dash.dotted) ()
      ; Hugin.axis ~grid:true "x"
      ; Hugin.axis ~grid:true "loss1"
      ; Hugin.legend ~side:(`Inside `Top_right) "curve"
      ]
    |> title "(a) Loss along the Newton path"
  in
  let rel =
    Nx.create Nx.float64 [| Array.length eps |]
      (Array.map2_exn actual model ~f:(fun a m -> (a -. m) /. a))
  in
  let b =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~title:"step multiplier ε" ex)
          ~y:
            (Hugin.num
               ~title:"(actual − model) / actual"
               rel)
          ~stroke:(solid blue)
          ~width:(solid 1.2)
          ()
      ; Hugin.rule
          ~y:(Hugin.floats [| 0. |])
          ~dash:(solid Hugin.Dash.dashed)
          ()
      ; Hugin.axis ~grid:true "x"
      ; Hugin.axis ~grid:true "y"
      ]
    |> title "(b) Relative model error"
  in
  save_fig ~w:640. ~h:320. "subspace-model.svg" (Hugin.grid [ [ a; b ] ])

(* ── Figure 6: the SOFO pipeline ─────────────────────────────────────────── *)

let figure_pipeline () =
  let box x0 x1 y0 y1 fill label shape =
    Hugin.layer
      [ Hugin.rect
          ~x:(Hugin.floats [| x0 |])
          ~x2:(Hugin.floats [| x1 |])
          ~y:(Hugin.floats [| y0 |])
          ~y2:(Hugin.floats [| y1 |])
          ~fill:(solid fill)
          ~stroke:(solid grey)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| (x0 +. x1) /. 2. |])
          ~y:(Hugin.floats [| ((y0 +. y1) /. 2.) +. 0.12 |])
          ~text:(Hugin.const (Hugin.Text.v label))
          ~fill:(solid dark_ink)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| (x0 +. x1) /. 2. |])
          ~y:(Hugin.floats [| ((y0 +. y1) /. 2.) -. 0.13 |])
          ~text:(Hugin.const (Hugin.Text.v shape))
          ~fill:(solid grey)
          ()
      ]
  in
  let arrow x0 x1 y =
    Hugin.line
      ~x:(Hugin.floats [| x0; x1 |])
      ~y:(Hugin.floats [| y; y |])
      ~stroke:(solid grey)
      ~width:(solid 1.2)
      ~dash:(solid Hugin.Dash.dashed)
      ()
  in
  let fig =
    Hugin.layer
      [ box 0.00 0.17 0.35 0.75 light "draw Θ" "P × k"
      ; arrow 0.17 0.22 0.55
      ; box 0.22 0.43 0.35 0.75 (color "#e8f0fb") "batched JVP" "one pass, k lanes"
      ; arrow 0.43 0.48 0.55
      ; box 0.48 0.67 0.35 0.75 (color "#eef6ee") "marks" "Σ Y^T H Y, k × k"
      ; arrow 0.67 0.72 0.55
      ; box 0.72 0.86 0.35 0.75 (color "#fdf0e3") "solve" "(S + γI)⁻¹"
      ; arrow 0.86 0.91 0.55
      ; box 0.91 1.00 0.35 0.75 (color "#e8f0fb") "shift" "θ − ηΘz"
      ; Hugin.rule
          ~x:(Hugin.floats [| 0.0 |])
          ~x2:(Hugin.floats [| 0.67 |])
          ~y:(Hugin.floats [| 0.20 |])
          ~stroke:(solid blue)
          ~dash:(solid Hugin.Dash.dashed)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| 0.335 |])
          ~y:(Hugin.floats [| 0.10 |])
          ~text:
            (Hugin.const
               (Hugin.Text.v "Rune.jit (sketch): one program, replayed with a fresh key"))
          ~fill:(solid blue)
          ()
      ; Hugin.rule
          ~x:(Hugin.floats [| 0.72 |])
          ~x2:(Hugin.floats [| 0.86 |])
          ~y:(Hugin.floats [| 0.20 |])
          ~stroke:(solid orange)
          ~dash:(solid Hugin.Dash.dashed)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| 0.79 |])
          ~y:(Hugin.floats [| 0.10 |])
          ~text:(Hugin.const (Hugin.Text.v "eager, O(k³)"))
          ~fill:(solid orange)
          ()
      ; Hugin.rule
          ~x:(Hugin.floats [| 0.91 |])
          ~x2:(Hugin.floats [| 1.00 |])
          ~y:(Hugin.floats [| 0.20 |])
          ~stroke:(solid blue)
          ~dash:(solid Hugin.Dash.dashed)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| 0.955 |])
          ~y:(Hugin.floats [| 0.10 |])
          ~text:(Hugin.const (Hugin.Text.v "Rune.jit"))
          ~fill:(solid blue)
          ()
      ; Hugin.axis ~show:false "x"
      ; Hugin.axis ~show:false "y"
      ]
    |> Hugin.coord (Hugin.Coord.cartesian ~aspect:0.42 ())
  in
  save_fig ~w:700. ~h:210. "sofo-pipeline.svg" fig

(* ── Figure 7: k tangent lanes through one pass ──────────────────────────── *)

let figure_lanes () =
  let stages = [| "state"; "[x, 1]·C"; "relu"; "W"; "prediction" |] in
  let n_stage = Array.length stages in
  let lanes = 8 in
  let width = 1.15 and gap = 0.45 in
  let x0 s = 1.2 +. (Float.of_int s *. (width +. gap)) in
  let x_end = x0 (n_stage - 1) +. width in
  let boxes =
    List.init n_stage ~f:(fun s ->
      Hugin.rect
        ~x:(Hugin.floats [| x0 s |])
        ~x2:(Hugin.floats [| x0 s +. width |])
        ~y:(Hugin.floats [| 0. |])
        ~y2:(Hugin.floats [| Float.of_int lanes |])
        ~fill:(solid (color "#eef2f7"))
        ~stroke:(solid light)
        ())
  in
  let lane_lines =
    List.init lanes ~f:(fun l ->
      Hugin.line
        ~x:(Hugin.floats [| 0.6; x_end +. 0.4 |])
        ~y:(Hugin.floats [| Float.of_int l +. 0.5; Float.of_int l +. 0.5 |])
        ~stroke:(solid (color "#6f93c4"))
        ~width:(solid 0.9)
        ())
  in
  let stage_labels =
    List.init n_stage ~f:(fun s ->
      Hugin.text
        ~x:(Hugin.floats [| x0 s +. (width /. 2.) |])
        ~y:(Hugin.floats [| Float.of_int lanes +. 0.9 |])
        ~text:(Hugin.const (Hugin.Text.v stages.(s)))
        ~fill:(solid ink)
        ())
  in
  let annotations =
    [ Hugin.text
        ~x:(Hugin.floats [| 0.5 |])
        ~y:(Hugin.floats [| Float.of_int lanes +. 1.8 |])
        ~text:(Hugin.const (Hugin.Text.v "k tangent lanes"))
        ~fill:(solid blue)
        ()
    ; Hugin.text
        ~x:(Hugin.floats [| 3.5 |])
        ~y:(Hugin.floats [| -0.9 |])
        ~text:
          (Hugin.const
             (Hugin.Text.v "lane i carries the i-th column of Θ; the primal pass is shared"))
        ~fill:(solid blue)
        ()
    ]
  in
  let fig =
    Hugin.layer
      (List.concat
         [ boxes; lane_lines; stage_labels; annotations
         ; [ Hugin.axis ~show:false "x"; Hugin.axis ~show:false "y" ]
         ])
    |> Hugin.coord (Hugin.Coord.cartesian ~aspect:0.45 ())
  in
  save_fig ~w:680. ~h:260. "jvp-lanes.svg" fig

(* ── Figure 8: memory against the horizon ────────────────────────────────── *)

let figure_memory () =
  let t = Nx.arange_f Nx.float64 1. 1025. 1. in
  let mb_per_step = 256. *. 400. *. 4. /. (1024. *. 1024.) in
  let bptt = Infix.(t *$ mb_per_step) in
  let s = mb_per_step *. Float.of_int k in
  let sofo = Nx.full Nx.float64 [| 1024 |] s in
  let fig =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~title:"horizon T (steps)" t)
          ~y:(Hugin.num ~title:"megabytes" bptt)
          ~stroke:(solid orange)
          ~width:(solid 1.3)
          ()
      ; Hugin.line
          ~x:(Hugin.num t)
          ~y:(Hugin.num sofo)
          ~stroke:(solid blue)
          ~dash:(solid Hugin.Dash.dashed)
          ~width:(solid 1.3)
          ()
      ; Hugin.rule
          ~x:(Hugin.floats [| 128. |])
          ~stroke:(solid grey)
          ~dash:(solid Hugin.Dash.dotted)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| 215. |])
          ~y:(Hugin.floats [| 395. |])
          ~text:(Hugin.const (Hugin.Text.v "T = k = 128"))
          ~fill:(solid grey)
          ()
      ; Hugin.text
          ~x:(Hugin.floats [| 620. |])
          ~y:(Hugin.floats [| 70. |])
          ~text:(Hugin.const (Hugin.Text.v "SOFO: k lanes, no tape"))
          ~fill:(solid blue)
          ()
    ; Hugin.text
        ~x:(Hugin.floats [| 530. |])
        ~y:(Hugin.floats [| 330. |])
        ~text:(Hugin.const (Hugin.Text.v "BPTT: hidden layer saved per step"))
        ~fill:(solid orange)
        ()
    ; Hugin.axis ~grid:true "x"
    ; Hugin.axis ~grid:true "y"
    ]
    |> title "Memory against the horizon"
  in
  save_fig ~w:520. ~h:300. "bptt-memory.svg" fig

(* ── Figure 9: what one sketch costs ─────────────────────────────────────── *)

let figure_cost () =
  let ks = [ 16; 32; 64; 128; 256 ] in
  let batch256 = minibatch (Rng.key 999) bs in
  let times =
    List.map ks ~f:(fun k ->
      let sk_step =
        if is_gpu
        then
          Sofo.Optim.sketch_jit
            ~beam:2
            ~parallel:8
            ~k
            placement
            Model.ptree
            data_ptree
            objective
        else
          Sofo.Optim.sketch_jit ~k placement Model.ptree data_ptree objective
      in
      let key = Rng.key 55 in
      let w = sk_step ~key ~aux:batch256 params0 in
      ignore (item [] w.Sofo.Optim.loss);
      let n = if is_gpu then 40 else 5 in
      let t0 = Unix.gettimeofday () in
      let last = ref w in
      for i = 1 to n do
        last := sk_step ~key:(Rng.fold_in key i) ~aux:batch256 params0
      done;
      ignore (item [] !last.Sofo.Optim.loss);
      let t = (Unix.gettimeofday () -. t0) /. Float.of_int n *. 1000. in
      Stdio.printf "  compiled sketch k=%d (batch %d, %s): %.2f ms\n%!" k bs device_label t;
      t)
  in
  let kx =
    Nx.create Nx.float64
      [| List.length ks |]
      (Array.of_list (List.map ks ~f:Float.of_int))
  in
  let ty =
    Nx.create Nx.float64 [| List.length ks |] (Array.of_list times)
  in
  let fig =
    Hugin.layer
      [ Hugin.line
          ~x:(Hugin.num ~scale:(lg ~name:"k" ()) ~title:"k" kx)
          ~y:(Hugin.num ~scale:(lg ~name:"ms" ()) ~title:"milliseconds per sketch" ty)
          ~stroke:(solid blue)
          ~width:(solid 1.3)
          ()
      ; Hugin.dot
          ~x:(Hugin.num ~scale:(lg ~name:"k" ()) kx)
          ~y:(Hugin.num ~scale:(lg ~name:"ms" ()) ty)
          ~fill:(solid blue)
          ~size:(solid 20.)
          ()
      ; Hugin.axis ~grid:true "k"
      ; Hugin.axis ~grid:true "ms"
      ]
    |> title (Printf.sprintf "One compiled sketch (batch %d, %s)" bs device_label)
  in
  save_fig ~w:420. ~h:280. "sketch-cost.svg" fig

(* ── the run ─────────────────────────────────────────────────────────────── *)

let () =
  Stdio.printf
    "device: %s (%s, eager kernels: %b)\n%!"
    device_label
    (Rig.name device)
    (Nx.Devices.has_kernels D.v);
  Stdio.printf
    "Lorenz: horizon %d, batch %d, hidden %d, P = %d, k = %d\n%!"
    horizon
    bs
    d_hidden
    params_count
    k;
  let spectra_at = [ 0; 10; 50; 200; 600 ] in
  let sofo, spectra =
    let r, s =
      sofo_run ~iters:600 ~lr:0.3 ~damping:(`Relative_from_top 1e-5) ~spectra_at
    in
    let total_t = (List.last_exn r.points).time in
    Stdio.printf
      "SOFO: %d iterations in %.2f s (%.2f ms/iter), final validation %.3g\n%!"
      (List.length r.points * 10)
      total_t
      (total_t /. Float.of_int (List.length r.points * 10) *. 1000.)
      (validate r.params);
    r, s
  in
  let adam_iters = if is_gpu then 8000 else 2000 in
  let adam =
    let r = adam_run ~iters:adam_iters ~lr:1e-3 ~name:"Adam" in
    let total_t = (List.last_exn r.points).time in
    Stdio.printf
      "Adam: %d iterations in %.2f s (%.2f ms/iter), final validation %.3g\n%!"
      adam_iters
      total_t
      (total_t /. Float.of_int adam_iters *. 1000.)
      (validate r.params);
    r
  in
  ignore green;
  figure_attractor ();
  figure_comparison sofo adam;
  figure_rollouts sofo adam;
  figure_curvature spectra;
  figure_model params0;
  figure_pipeline ();
  figure_lanes ();
  figure_memory ();
  figure_cost ();
  if !warnings > 0 then Stdio.eprintf "%d figure warning(s)\n%!" !warnings
