import '@fontsource/bagel-fat-one/latin-400.css';
import '@fontsource-variable/onest';
import './style.css';
import { mountDashboard } from './dashboard.js';
import { LB, rangeProblem } from './engine.js';
import { linkLatestRelease } from './release.js';

const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;
const dashboard = mountDashboard({ reducedMotion });
const $ = (id) => document.getElementById(id);
let range = { from: 82, to: 70, unit: 'kg' };
linkLatestRelease();

const journey = document.getElementById('journey');
const kg = document.getElementById('kg');
const GAUGE = [[255, 111, 82], [255, 145, 71], [255, 190, 61], [201, 225, 82], [79, 220, 174]];
let scene = null;

function onScroll() {
  const p = Math.min(Math.max(scrollY / (journey.offsetHeight - innerHeight), 0), 1);
  const x = p * (GAUGE.length - 1);
  const i = Math.min(Math.floor(x), GAUGE.length - 2);
  const rgb = GAUGE[i].map((c, k) => Math.round(c + (GAUGE[i + 1][k] - c) * (x - i)));
  document.documentElement.style.setProperty('--page', `rgb(${rgb})`);
  kg.textContent = (range.from + (range.to - range.from) * p).toFixed(1);
  // To gain, the penguin climbs the same steps from the bottom.
  scene?.setProgress(range.to > range.from ? 1 - p : p);
}
const labelSteps = () => scene?.setRange(Math.max(range.from, range.to), Math.min(range.from, range.to));
function applyRange() {
  $('kgUnit').textContent = range.unit;
  labelSteps();
  dashboard.setRange(range);
  onScroll();
}
function readRange() {
  const next = { from: +$('from').value, to: +$('to').value, unit: $('unit').value };
  const problem = rangeProblem(next);
  $('rangeNote').textContent = problem ?? `${+Math.abs(next.from - next.to).toFixed(1)} ${next.unit} to ${next.to > next.from ? 'gain' : 'lose'}. Scroll to walk it.`;
  if (problem) return;
  range = next;
  applyRange();
}
$('range').addEventListener('submit', (e) => e.preventDefault());
$('range').addEventListener('input', (e) => {
  if (e.target === $('unit')) {
    // Same weights, other unit.
    const f = e.target.value === 'lb' ? LB : 1 / LB;
    for (const id of ['from', 'to']) if ($(id).value) $(id).value = +($(id).value * f).toFixed(1);
  }
  readRange();
});
addEventListener('scroll', onScroll, { passive: true });
addEventListener('resize', onScroll);

async function start() {
  try {
    // The numerals on the steps are painted with the display font, so wait for it.
    const [{ createScene }] = await Promise.all([import('./scene.js'), document.fonts.load('100px "Bagel Fat One"', '0123456789')]);
    scene = createScene(document.getElementById('scene'), { reducedMotion });
    labelSteps();
    if (!reducedMotion) addEventListener('pointermove', (e) => scene.setPointer((e.clientX / innerWidth) * 2 - 1, (e.clientY / innerHeight) * 2 - 1), { passive: true });
    new IntersectionObserver(([e]) => scene.setVisible(e.isIntersecting)).observe(journey);
    onScroll();
  } catch (err) {
    console.warn('3D scene unavailable, showing the logo instead', err);
    document.documentElement.classList.add('no-gl');
  }
}
onScroll();
start();
