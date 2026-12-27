// The scoring and trend rules of lib/core/logic.dart, for the demo. Keep the two in step.

export const LB = 2.2046226218;

/** Plugins offered in the demo. engine.test.js checks the names against lib/core/plugins.dart. */
export const PLUGINS = [
  { name: 'Workouts', items: ['Cardio', 'Stretching', 'Active minutes'] },
  { name: 'Food diary', items: ['Protein', 'Fibre', 'Fruit and vegetables'] },
  { name: 'Eating window', items: ['Overnight fast'] },
  { name: 'Health', items: ['Took my medicine'] },
  { name: 'Study and work', items: ['Coding problem', 'Study'] },
  { name: 'Desk life', items: ['Desk stretch', 'Lunch away from the desk', 'Breaks standing up'] },
  { name: 'Reading', items: ['Reading'] },
  { name: 'Screen time', items: ['No Instagram', 'No reels or shorts', 'No doom scrolling', 'Screen time'] },
  { name: 'Self-control', items: ['No porn', 'No smoking', 'Coffee'] },
  { name: 'Mind and evening', items: ['Time outdoors', 'Meditation'] },
];

/** Every item weighs the same. A rest day only asks for water and sleep. */
export function scoreOf({ habits, water, sleep, rest }) {
  const items = [...(rest ? [] : habits), water, sleep];
  const left = items.filter((kept) => !kept).length;
  return { score: Math.round((100 * (items.length - left)) / items.length), left };
}

/** Least-squares line through one weight per day. */
export function trend(weights) {
  const n = weights.length;
  let sx = 0, sy = 0, sxy = 0, sxx = 0;
  weights.forEach((y, x) => { sx += x; sy += y; sxy += x * y; sxx += x * x; });
  const slope = (n * sxy - sx * sy) / (n * sxx - sx * sx);
  return { slope, intercept: (sy - slope * sx) / n };
}

/** Days until the line reaches the goal: 0 when there, null when it is not heading there within three years. */
export function arrival({ slope, intercept }, lastDay, goal, gain = false) {
  const level = intercept + slope * lastDay;
  if (gain ? level >= goal : level <= goal) return 0;
  if (gain ? slope * 7 < 0.02 : slope * 7 > -0.02) return null;
  const days = Math.ceil((goal - level) / slope);
  return days > 3 * 365 ? null : days;
}

/** Why these weights cannot be shown, or null. */
export function rangeProblem({ from, to, unit }) {
  const [min, max] = unit === 'lb' ? [66, 660] : [30, 300];
  if (!(from >= min && from <= max && to >= min && to <= max)) return `Use weights from ${min} to ${max} ${unit}.`;
  return to !== from ? null : 'Your goal is the same as your weight now.';
}
