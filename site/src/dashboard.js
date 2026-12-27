import { arrival, PLUGINS, scoreOf, trend } from './engine.js';

const $ = (id) => document.getElementById(id);
// Sample day-to-day noise in kilograms, oldest first. Today comes from the slider.
const NOISE = [0, .2, -.2, 0, -.1, .1, -.3, .2, 0, -.2, .1, .3, -.2, .1, -.2, .2, 0, -.2, .1, -.1];
const HABITS = ['Exercise', 'No added sugar', 'No fast food'];
const GAUGE = ['#e8412c', '#f0701f', '#c98a00', '#5d9411', '#0f8f63'];

export function mountDashboard({ reducedMotion }) {
  const state = { done: new Set(['Exercise', 'No added sugar']), plugins: new Set(), rest: false, water: 2.5, sleep: 6.5 };
  let range, history, today;

  $('plugins').innerHTML = PLUGINS.map((p) => `<button type="button" data-p="${p.name}" aria-pressed="false">${p.name}</button>`).join('');
  $('plugins').addEventListener('click', (e) => {
    const name = e.target.closest('button')?.dataset.p;
    if (!name) return;
    state.plugins[state.plugins.has(name) ? 'delete' : 'add'](name);
    tiles();
    draw();
  });
  $('tiles').addEventListener('click', (e) => {
    const k = e.target.closest('button')?.dataset.k;
    if (!k) return;
    state.done[state.done.has(k) ? 'delete' : 'add'](k);
    draw();
  });
  $('rest').addEventListener('click', () => { state.rest = !state.rest; draw(); });
  $('kgIn').addEventListener('input', (e) => { today = +e.target.value; draw(); });
  $('waterIn').addEventListener('input', (e) => { state.water = +e.target.value; draw(); });
  $('sleepIn').addEventListener('input', (e) => { state.sleep = +e.target.value; draw(); });

  const habits = () => [...HABITS, ...PLUGINS.filter((p) => state.plugins.has(p.name)).flatMap((p) => p.items)];
  function tiles() {
    $('tiles').innerHTML = habits().map((label) => `<button class="tile" type="button" data-k="${label}" aria-pressed="false"><i></i>${label}</button>`).join('');
  }

  const N = 25;
  $('gauge').innerHTML = Array.from({ length: N }, (_, i) => {
    const a = 225 - (i / (N - 1)) * 270;
    return `<rect x="-5" y="-98" width="10" height="26" rx="5" transform="translate(110 110) rotate(${90 - a})"/>`;
  }).join('');
  const segs = [...$('gauge').children];

  let shown = 0;
  let raf = 0;
  function countTo(total) {
    cancelAnimationFrame(raf);
    const from = shown;
    const t0 = performance.now();
    const tick = (now) => {
      const f = reducedMotion ? 1 : Math.min((now - t0) / 450, 1);
      shown = from + (total - from) * (1 - (1 - f) ** 3);
      $('score').value = Math.round(shown);
      segs.forEach((s, i) => {
        const on = shown > 0 && i / (N - 1) <= shown / 100;
        s.setAttribute('fill', on ? GAUGE[Math.min(4, Math.floor((i / N) * 5))] : '#d9ad1c');
      });
      if (f < 1) raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
  }

  function chart(weights, line) {
    const svg = $('chart');
    const w = svg.clientWidth;
    const h = svg.clientHeight;
    if (!w) return;
    const [l, r, t, b] = [34, 44, 14, 26];
    const lo = Math.floor(Math.min(...weights) - 0.2);
    const hi = Math.ceil(Math.max(...weights) + 0.2);
    const X = (i) => l + (i / (weights.length - 1)) * (w - l - r);
    const Y = (v) => t + ((hi - v) / (hi - lo)) * (h - t - b);
    const pts = weights.map((v, i) => `${X(i).toFixed(1)},${Y(v).toFixed(1)}`);
    const last = weights.length - 1;
    const gap = Math.ceil((hi - lo) / 5);
    let grid = '';
    for (let v = lo; v <= hi; v += gap) grid += `<line x1="${l}" x2="${w - r}" y1="${Y(v)}" y2="${Y(v)}" stroke="#e6d6b8"/><text x="0" y="${Y(v) + 4}">${v}</text>`;
    const fit = (i) => line.intercept + line.slope * i;
    svg.innerHTML = `${grid}
      <text x="${l}" y="${h - 4}">20 days ago</text><text x="${w - r}" y="${h - 4}" text-anchor="end">Today</text>
      <polygon points="${X(0)},${h - b} ${pts.join(' ')} ${X(last)},${h - b}" fill="#7a4dff" opacity=".14"/>
      <polyline points="${pts.join(' ')}" fill="none" stroke="#7a4dff" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/>
      <line x1="${X(0)}" y1="${Y(fit(0))}" x2="${X(last)}" y2="${Y(fit(last))}" stroke="#10141c" stroke-width="2.5" stroke-dasharray="2 7" stroke-linecap="round"/>
      <circle cx="${X(last)}" cy="${Y(weights[last])}" r="8" fill="#7a4dff" stroke="#fff4e0" stroke-width="3"/>
      <text x="${X(last) + 13}" y="${Y(weights[last]) + 5}" style="fill:#10141c">${weights[last].toFixed(1)}</text>`;
  }

  function draw() {
    const { score, left } = scoreOf({ habits: habits().map((h) => state.done.has(h)), water: state.water >= 2.5, sleep: state.sleep >= 7, rest: state.rest });
    countTo(score);
    $('left').textContent = left === 0 ? 'all done' : `${left} left today`;
    for (const b of $('tiles').children) b.setAttribute('aria-pressed', state.done.has(b.dataset.k));
    for (const b of $('plugins').children) b.setAttribute('aria-pressed', state.plugins.has(b.dataset.p));
    $('rest').setAttribute('aria-pressed', state.rest);
    $('rest').textContent = state.rest ? 'Rest day is on' : 'Make it a rest day';
    $('kgOut').value = `${today.toFixed(1)} ${range.unit}`;
    $('waterOut').value = `${state.water} L`;
    $('sleepOut').value = `${state.sleep} h`;

    const weights = [...history, today];
    const line = trend(weights);
    chart(weights, line);
    const days = arrival(line, weights.length - 1, range.to, range.to > range.from);
    const rate = `${Math.abs(line.slope * 7).toFixed(1)} ${range.unit} a week ${line.slope < 0 ? 'down' : 'up'}`;
    $('arrive').textContent = days === null
      ? `${rate}. No arrival date until the trend turns ${range.to > range.from ? 'up' : 'down'}.`
      : days === 0 ? 'You are at your goal.' : `${rate}. At this pace you reach ${range.to} ${range.unit} around ${new Date(Date.now() + days * 864e5).toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric' })}.`;
  }

  /** Puts the sample history part of the way between the visitor's two weights. */
  function setRange(next) {
    range = next;
    const scale = range.unit === 'lb' ? 2.2046 : 1;
    const { from, to } = range;
    const now = from - (from - to) * 0.55;
    const perDay = Math.sign(from - to) * Math.min(from * (to > from ? 0.0004 : 0.0009), Math.abs(from - to) / 45);
    history = NOISE.map((n, i) => now + perDay * (20 - i) + n * scale * Math.min(1, Math.abs(from - to) / scale / 5) * (to > from ? 0.5 : 1));
    today = +(now - perDay).toFixed(1);
    const slack = Math.max(Math.abs(perDay) * 25, 1);
    Object.assign($('kgIn'), { min: (now - slack).toFixed(1), max: (now + slack).toFixed(1), value: today });
    draw();
  }

  tiles();
  setRange({ from: 82, to: 70, unit: 'kg' });
  new ResizeObserver(() => chart([...history, today], trend([...history, today]))).observe($('chart'));

  if (!reducedMotion && matchMedia('(hover: hover) and (min-width: 821px)').matches) {
    const demo = $('dashboard');
    const tilt = $('tilt');
    demo.addEventListener('pointermove', (e) => {
      const r = demo.getBoundingClientRect();
      tilt.style.setProperty('--ry', `${((e.clientX - r.left) / r.width - 0.5) * 9}deg`);
      tilt.style.setProperty('--rx', `${-((e.clientY - r.top) / r.height - 0.5) * 8}deg`);
    });
    demo.addEventListener('pointerleave', () => { tilt.style.removeProperty('--rx'); tilt.style.removeProperty('--ry'); });
  }
  return { setRange };
}
