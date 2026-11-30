(() => {
const notes = [{"id":"c67926ee","title":"A Jacobian-vector product in one forward pass","url":"/sofo-forest/notes/c67926ee/","tags":["jvp"],"aliases":[]},
{"id":"f9078548","title":"A little loss knows its own curvature","url":"/sofo-forest/notes/f9078548/","tags":["ggn"],"aliases":[]},
{"id":"f18d87ad","title":"A rule runs on values or is traced, and that decides the API","url":"/sofo-forest/notes/f18d87ad/","tags":["rune"],"aliases":[]},
{"id":"3c37e763","title":"A sketch is a random subspace of parameter space","url":"/sofo-forest/notes/3c37e763/","tags":["method"],"aliases":[]},
{"id":"a8825359","title":"A total is a write-only sum the compiler understands","url":"/sofo-forest/notes/a8825359/","tags":["rune"],"aliases":[]},
{"id":"986f1bdf","title":"Adam on the same objective","url":"/sofo-forest/notes/986f1bdf/","tags":["rnn"],"aliases":[]},
{"id":"45061fb9","title":"Backpropagation through time has a horizon-sized tape","url":"/sofo-forest/notes/45061fb9/","tags":["rnn"],"aliases":[]},
{"id":"cc465574","title":"Batched JVPs carry k tangents through one pass","url":"/sofo-forest/notes/cc465574/","tags":["jvp"],"aliases":[]},
{"id":"a73f4013","title":"Blocks add across little losses","url":"/sofo-forest/notes/a73f4013/","tags":["ggn"],"aliases":[]},
{"id":"63dae16a","title":"Constant memory in the horizon","url":"/sofo-forest/notes/63dae16a/","tags":["method"],"aliases":[]},
{"id":"8e954634","title":"Custom directions come first","url":"/sofo-forest/notes/8e954634/","tags":["method"],"aliases":[]},
{"id":"21e2f301","title":"Damping is relative to the curvature","url":"/sofo-forest/notes/21e2f301/","tags":["method"],"aliases":[]},
{"id":"6fb119e1","title":"Directions live in a parameter tree","url":"/sofo-forest/notes/6fb119e1/","tags":["method"],"aliases":[]},
{"id":"610bcd12","title":"Forward mode costs a pass per direction","url":"/sofo-forest/notes/610bcd12/","tags":["jvp"],"aliases":[]},
{"id":"e86c25fd","title":"Forward mode wins when k is much smaller than P","url":"/sofo-forest/notes/e86c25fd/","tags":["jvp"],"aliases":[]},
{"id":"1d8cfdf8","title":"Four reading paths through the forest","url":"/sofo-forest/notes/1d8cfdf8/","tags":["meta"],"aliases":[]},
{"id":"775e9dc5","title":"Gallery of figures","url":"/sofo-forest/notes/775e9dc5/","tags":["meta"],"aliases":[]},
{"id":"10a9b031","title":"Generalized Gauss-Newton is JᵀHJ","url":"/sofo-forest/notes/10a9b031/","tags":["ggn"],"aliases":[]},
{"id":"6bbf2f24","title":"Hessian-vector products are the escape hatch","url":"/sofo-forest/notes/6bbf2f24/","tags":["ggn"],"aliases":[]},
{"id":"c65b96ad","title":"Index of all notes","url":"/sofo-forest/notes/c65b96ad/","tags":["meta"],"aliases":[]},
{"id":"39000419","title":"Keys are tensors, so a fresh subspace replays","url":"/sofo-forest/notes/39000419/","tags":["rune"],"aliases":[]},
{"id":"7b590214","title":"Long-horizon RNN training is a memory problem","url":"/sofo-forest/notes/7b590214/","tags":["rnn"],"aliases":[]},
{"id":"index","title":"Map of the SOFO forest","url":"/sofo-forest/notes/index/","tags":["meta"],"aliases":["index","forest map","start here"]},
{"id":"d2bfda22","title":"Marks are made when the loss is traced","url":"/sofo-forest/notes/d2bfda22/","tags":["impl"],"aliases":[]},
{"id":"d66dbbaa","title":"Marks survive scan, remat and vmap","url":"/sofo-forest/notes/d66dbbaa/","tags":["rune"],"aliases":[]},
{"id":"be8dd3fd","title":"Mean squared error has constant curvature","url":"/sofo-forest/notes/be8dd3fd/","tags":["ggn"],"aliases":[]},
{"id":"63172539","title":"Notation and provenance","url":"/sofo-forest/notes/63172539/","tags":["meta"],"aliases":[]},
{"id":"7160b240","title":"Nx.check raises where the matrix lies","url":"/sofo-forest/notes/7160b240/","tags":["impl"],"aliases":[]},
{"id":"2b61792b","title":"Optim.state is a key and a counter","url":"/sofo-forest/notes/2b61792b/","tags":["impl"],"aliases":[]},
{"id":"522da868","title":"Reading the Lorenz comparison","url":"/sofo-forest/notes/522da868/","tags":["rnn"],"aliases":[]},
{"id":"51732c02","title":"Reverse mode outside forward mode still works","url":"/sofo-forest/notes/51732c02/","tags":["jvp"],"aliases":[]},
{"id":"0062f472","title":"Rune is SOFO's implementation language","url":"/sofo-forest/notes/0062f472/","tags":["rune"],"aliases":[]},
{"id":"0a034235","title":"Rune.jit caches per closure","url":"/sofo-forest/notes/0a034235/","tags":["rune"],"aliases":[]},
{"id":"bcd5ecc2","title":"SOFO in one page","url":"/sofo-forest/notes/bcd5ecc2/","tags":["method"],"aliases":[]},
{"id":"e26618ec","title":"Second order without backpropagation","url":"/sofo-forest/notes/e26618ec/","tags":["method"],"aliases":[]},
{"id":"5d173704","title":"Sketch.run, walked through","url":"/sofo-forest/notes/5d173704/","tags":["impl"],"aliases":[]},
{"id":"6215c4a6","title":"Softmax cross-entropy curvature is diag p − p pᵀ","url":"/sofo-forest/notes/6215c4a6/","tags":["ggn"],"aliases":[]},
{"id":"e28dd9f2","title":"The GGN is the Hessian of the linearised model","url":"/sofo-forest/notes/e28dd9f2/","tags":["ggn"],"aliases":[]},
{"id":"93ba8679","title":"The Hessian is never formed","url":"/sofo-forest/notes/93ba8679/","tags":["jvp"],"aliases":[]},
{"id":"e93ffbb2","title":"The Lorenz endpoint task","url":"/sofo-forest/notes/e93ffbb2/","tags":["rnn"],"aliases":[]},
{"id":"f91cdef2","title":"The RNN in the Lorenz example","url":"/sofo-forest/notes/f91cdef2/","tags":["rnn"],"aliases":[]},
{"id":"d48209f0","title":"The SOFO loop in the Lorenz example","url":"/sofo-forest/notes/d48209f0/","tags":["rnn"],"aliases":[]},
{"id":"09fd1f58","title":"The aux tree is data, not a parameter","url":"/sofo-forest/notes/09fd1f58/","tags":["impl"],"aliases":[]},
{"id":"b4681c68","title":"The cap on k is the number of float parameters","url":"/sofo-forest/notes/b4681c68/","tags":["method"],"aliases":[]},
{"id":"7955b0cf","title":"The curvature descriptions are a small algebra","url":"/sofo-forest/notes/7955b0cf/","tags":["ggn"],"aliases":[]},
{"id":"5983702c","title":"The damped k×k solve is the whole update","url":"/sofo-forest/notes/5983702c/","tags":["method"],"aliases":[]},
{"id":"7eb25317","title":"The four test suites","url":"/sofo-forest/notes/7eb25317/","tags":["impl"],"aliases":[]},
{"id":"2e354d1d","title":"The gradient sketch is the tangent of the loss","url":"/sofo-forest/notes/2e354d1d/","tags":["jvp"],"aliases":[]},
{"id":"0c0f86ed","title":"The mark enters with weight one","url":"/sofo-forest/notes/0c0f86ed/","tags":["ggn"],"aliases":[]},
{"id":"f0e18897","title":"The mark's extent is an OCaml effect","url":"/sofo-forest/notes/f0e18897/","tags":["rune"],"aliases":[]},
{"id":"98c82330","title":"The sketch is four nested transformations","url":"/sofo-forest/notes/98c82330/","tags":["rune"],"aliases":[]},
{"id":"2a631187","title":"The sketch measures parameters, not data","url":"/sofo-forest/notes/2a631187/","tags":["method"],"aliases":[]},
{"id":"c28a8f77","title":"The sketch's float64 waist","url":"/sofo-forest/notes/c28a8f77/","tags":["impl"],"aliases":[]},
{"id":"3cacc8e1","title":"The sketched GGN is exact on a quadratic","url":"/sofo-forest/notes/3cacc8e1/","tags":["ggn"],"aliases":[]},
{"id":"5f59e24f","title":"The solve is eager, the sketch and shift compile","url":"/sofo-forest/notes/5f59e24f/","tags":["impl"],"aliases":[]},
{"id":"5df2536d","title":"The tangent of a scan is a scan","url":"/sofo-forest/notes/5df2536d/","tags":["jvp"],"aliases":[]},
{"id":"427a4141","title":"Three ways to invert the damped spectrum","url":"/sofo-forest/notes/427a4141/","tags":["method"],"aliases":[]},
{"id":"df03c520","title":"Truncation, meta-training and constant memory","url":"/sofo-forest/notes/df03c520/","tags":["rnn"],"aliases":[]},
{"id":"8062e74e","title":"What JAX would have made hard","url":"/sofo-forest/notes/8062e74e/","tags":["rune"],"aliases":[]},
{"id":"bb476721","title":"What one sketch costs","url":"/sofo-forest/notes/bb476721/","tags":["method"],"aliases":[]},
{"id":"bde32ea6","title":"What the curvature spectrum says","url":"/sofo-forest/notes/bde32ea6/","tags":["rnn"],"aliases":[]},
{"id":"8a4ad48d","title":"Whitening the drawn basis","url":"/sofo-forest/notes/8a4ad48d/","tags":["method"],"aliases":[]},
{"id":"71c0ad89","title":"Why SOFO suits long-horizon RNNs","url":"/sofo-forest/notes/71c0ad89/","tags":["rnn"],"aliases":[]},
{"id":"2041910d","title":"Why the GGN and not the Hessian","url":"/sofo-forest/notes/2041910d/","tags":["ggn"],"aliases":[]},
{"id":"16984540","title":"apply and shift: from coordinates to parameters","url":"/sofo-forest/notes/16984540/","tags":["impl"],"aliases":[]},
{"id":"4da622e8","title":"custom_jvp is where a mark becomes a rule","url":"/sofo-forest/notes/4da622e8/","tags":["rune"],"aliases":[]},
{"id":"2b74c510","title":"detach says what a rule may capture","url":"/sofo-forest/notes/2b74c510/","tags":["rune"],"aliases":[]},
{"id":"e089d8e9","title":"gram accumulates ΘΘᵀ one leaf at a time","url":"/sofo-forest/notes/e089d8e9/","tags":["impl"],"aliases":[]},
{"id":"d99d0704","title":"sketch_jit takes three input trees","url":"/sofo-forest/notes/d99d0704/","tags":["impl"],"aliases":[]},
{"id":"daf4eb05","title":"vmap names its axis, so a rule can read its lanes","url":"/sofo-forest/notes/daf4eb05/","tags":["rune"],"aliases":[]}];
const $ = (id) => document.getElementById(id);
let active = 0;
const modal = $('search-modal'), input = $('search-input'), results = $('search-results');
if (!modal || !input || !results) return;
const hay = (n) => [n.title, n.id, ...(n.tags || []), ...(n.aliases || [])].join(' ').toLowerCase();
const score = (n, q) => { const h = hay(n); const t = n.title.toLowerCase(); if (t === q) return 100; if (t.startsWith(q)) return 80; if (h.includes(q)) return 40 - Math.min(20, h.indexOf(q)); return -1; };
function escapeHtml(s) { return s.replace(/[&<>"]/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c])); }
function render() {
  const q = input.value.trim().toLowerCase();
  const matches = (q ? notes.map(n => [score(n, q), n]).filter(x => x[0] >= 0).sort((a,b) => b[0] - a[0] || a[1].title.localeCompare(b[1].title)).map(x => x[1]) : notes).slice(0, 12);
  active = Math.min(active, Math.max(0, matches.length - 1));
  results.innerHTML = matches.length ? matches.map((n, i) => `<li><a href="${n.url}" class="block px-4 py-3 no-underline text-gray-300 hover:bg-gray-800 transition-colors" ${i === active ? 'style="background:rgb(55 65 81)"' : ''}><span class="block text-gray-200 font-semibold">${escapeHtml(n.title)}</span><span class="block text-gray-500 text-xs mt-0.5">${escapeHtml(n.tags.map(t => '#' + t).join(' '))}</span></a></li>`).join('') : '<li class="text-gray-500 px-4 py-3">No matching notes</li>';
}
function openSearch() { modal.hidden = false; active = 0; input.value = ''; render(); setTimeout(() => input.focus(), 0); }
function closeSearch() { modal.hidden = true; }
const openBtn = $('search-open');
openBtn && openBtn.addEventListener('click', openSearch);
document.addEventListener('keydown', (e) => {
  if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') { e.preventDefault(); openSearch(); return; }
  if (modal.hidden) return;
  if (e.key === 'Escape') { e.preventDefault(); closeSearch(); }
  if (e.key === 'ArrowDown') { e.preventDefault(); active++; render(); }
  if (e.key === 'ArrowUp') { e.preventDefault(); active = Math.max(0, active - 1); render(); }
  if (e.key === 'Enter') { const links = results.querySelectorAll('a'); const a = links[active] || links[0]; if (a) a.click(); }
});
modal.addEventListener('click', (e) => { if (e.target === modal) closeSearch(); });
input.addEventListener('input', () => { active = 0; render(); });
const thm = document.getElementById('theme-toggle');
thm && thm.addEventListener('click', () => {
  const h = document.documentElement;
  const c = h.getAttribute('data-theme') || 'dark';
  const n = c === 'dark' ? 'light' : 'dark';
  h.setAttribute('data-theme', n);
  localStorage.setItem('eg-theme', n);
});
})();
