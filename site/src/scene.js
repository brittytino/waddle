import * as THREE from 'three';

// The hero scene: a penguin hops down thirteen steps from the start weight to the goal.
// `setProgress(0..1)` is driven by scroll; everything else is derived from it.

export const STEPS = 13;
const TURN = 0.52;
const RADIUS = 4.4;
const DROP = 1.05;
const INK = 0x10141c;
const CREAM = 0xfff4e0;

// The gauge in the app's logo, warm at the start and green at the goal.
const GAUGE = ['#ff6f52', '#ff9147', '#ffbe3d', '#c9e152', '#4fdcae'].map((c) => new THREE.Color(c));

export function gaugeColor(t, out = new THREE.Color()) {
  const x = Math.min(Math.max(t, 0), 1) * (GAUGE.length - 1);
  const i = Math.min(Math.floor(x), GAUGE.length - 2);
  return out.copy(GAUGE[i]).lerp(GAUGE[i + 1], x - i);
}

const mat = (color, opts = {}) => new THREE.MeshStandardMaterial({ color, roughness: 0.55, ...opts });

function mesh(geometry, material, position = [0, 0, 0], scale = [1, 1, 1], rotation = [0, 0, 0]) {
  const m = new THREE.Mesh(geometry, material);
  m.position.set(...position);
  m.scale.set(...scale);
  m.rotation.set(...rotation);
  m.castShadow = true;
  m.receiveShadow = true;
  return m;
}

const ball = new THREE.SphereGeometry(1, 40, 28);

function buildPenguin() {
  const g = new THREE.Group();
  const ink = mat(0x1b2230, { roughness: 0.7 });
  const hood = mat(0x2a3448, { roughness: 0.85 });
  const cream = mat(CREAM);
  const orange = mat(0xff9d1f);
  const teal = mat(0x4fdcae, { emissive: 0x4fdcae, emissiveIntensity: 0.35 });

  g.add(mesh(ball, hood, [0, 0.78, 0], [0.74, 0.8, 0.66]));
  const hem = mesh(new THREE.TorusGeometry(0.56, 0.1, 14, 40), hood, [0, 0.25, 0], [1.05, 0.95, 1], [Math.PI / 2, 0, 0]);
  const collar = mesh(new THREE.TorusGeometry(0.46, 0.17, 16, 40), hood, [0, 1.36, -0.02], [1.08, 1, 1], [Math.PI / 2 - 0.12, 0, 0]);
  g.add(hem, collar);

  const head = new THREE.Group();
  head.position.set(0, 1.78, 0);
  head.add(
    mesh(ball, ink, [0, 0, 0], [0.62, 0.58, 0.56]),
    mesh(ball, cream, [-0.2, -0.02, 0.24], [0.31, 0.34, 0.33]),
    mesh(ball, cream, [0.2, -0.02, 0.24], [0.31, 0.34, 0.33]),
    mesh(ball, cream, [0, -0.2, 0.22], [0.42, 0.28, 0.34]),
    mesh(new THREE.ConeGeometry(0.13, 0.34, 24), orange, [0, -0.1, 0.68], [1.25, 1, 0.8], [Math.PI / 2, 0, 0]),
    mesh(new THREE.ConeGeometry(0.07, 0.28, 12), ink, [0.05, 0.6, -0.04], [1, 1, 1], [0, 0, -0.7]),
    mesh(new THREE.ConeGeometry(0.07, 0.22, 12), ink, [-0.04, 0.58, 0], [1, 1, 1], [0, 0, -0.35]),
  );
  // The headband from the logo, knotted at the side.
  const red = mat(0xff5a3c, { side: THREE.DoubleSide });
  const tail = new THREE.ConeGeometry(0.1, 0.34, 4);
  head.add(
    mesh(new THREE.SphereGeometry(1, 48, 8, 0, Math.PI * 2, 0.7, 0.36), red, [0, 0, 0], [0.645, 0.605, 0.585]),
    mesh(tail, red, [0.68, 0.3, -0.1], [1, 1, 0.35], [0, 0.3, 1.25]),
    mesh(tail, red, [0.66, 0.18, -0.12], [0.9, 0.9, 0.35], [0, 0.3, 0.75]),
  );
  const eyes = [-1, 1].map((s) => {
    const eye = new THREE.Group();
    eye.position.set(0.21 * s, 0.05, 0.54);
    eye.add(
      mesh(ball, mat(INK, { roughness: 0.2 }), [0, 0, 0], [0.075, 0.1, 0.05]),
      mesh(ball, mat(0xffffff), [0.022, 0.035, 0.045], [0.022, 0.026, 0.015]),
    );
    head.add(eye, mesh(new THREE.CapsuleGeometry(0.026, 0.15, 6, 10), mat(INK), [0.21 * s, 0.2, 0.54], [1, 1, 1], [0, 0, Math.PI / 2 + 0.42 * s]));
    return eye;
  });
  g.add(head);

  const arms = [-1, 1].map((s) => {
    const arm = new THREE.Group();
    arm.position.set(0.62 * s, 1.18, 0.05);
    arm.add(
      mesh(new THREE.CapsuleGeometry(0.16, 0.46, 8, 18), hood, [0.08 * s, -0.32, 0], [1, 1, 1], [0, 0, 0.22 * s]),
      mesh(ball, ink, [0.15 * s, -0.68, 0.02], [0.16, 0.17, 0.15]),
    );
    if (s === -1) {
      arm.add(
        mesh(new THREE.TorusGeometry(0.155, 0.035, 10, 24), ink, [-0.13, -0.53, 0], [1, 1, 1], [Math.PI / 2, 0.22, 0]),
        mesh(new THREE.BoxGeometry(0.16, 0.16, 0.05), teal, [-0.14, -0.53, 0.17]),
      );
    }
    g.add(arm);
    return arm;
  });

  const star = new THREE.Shape();
  for (let i = 0; i < 8; i++) {
    const r = i % 2 ? 0.035 : 0.14;
    const a = (i * Math.PI) / 4;
    star[i ? 'lineTo' : 'moveTo'](Math.sin(a) * r, Math.cos(a) * r);
  }
  g.add(mesh(new THREE.ExtrudeGeometry(star, { depth: 0.04, bevelEnabled: false }), teal, [0.28, 0.95, 0.58], [1, 1, 1], [-0.1, 0.4, 0]));
  g.add(mesh(ball, orange, [-0.27, 0.07, 0.24], [0.24, 0.08, 0.32]), mesh(ball, orange, [0.27, 0.07, 0.24], [0.24, 0.08, 0.32]));
  return { group: g, head, eyes, arms };
}

function numeralTexture(text) {
  const c = document.createElement('canvas');
  c.width = c.height = 256;
  const x = c.getContext('2d');
  x.fillStyle = '#10141c';
  x.font = `${text.length > 2 ? 122 : 170}px "Bagel Fat One", sans-serif`;
  x.textAlign = 'center';
  x.textBaseline = 'middle';
  x.fillText(text, 128, 138);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = 4;
  return t;
}

function roundedSlab(w, h, d, r) {
  const s = new THREE.Shape();
  const [x, y] = [-w / 2, -d / 2];
  s.moveTo(x + r, y);
  s.lineTo(x + w - r, y).quadraticCurveTo(x + w, y, x + w, y + r);
  s.lineTo(x + w, y + d - r).quadraticCurveTo(x + w, y + d, x + w - r, y + d);
  s.lineTo(x + r, y + d).quadraticCurveTo(x, y + d, x, y + d - r);
  s.lineTo(x, y + r).quadraticCurveTo(x, y, x + r, y);
  const g = new THREE.ExtrudeGeometry(s, { depth: h, bevelSize: 0.07, bevelThickness: 0.07, bevelSegments: 4, curveSegments: 10 });
  g.rotateX(-Math.PI / 2);
  g.translate(0, -h - 0.07, 0);
  return g;
}

// Things the penguin collects on the way down.
const props = {
  dumbbell() {
    const g = new THREE.Group();
    const steel = mat(0xe9edf5, { metalness: 0.4, roughness: 0.3 });
    const red = mat(0xff4d5e);
    g.add(mesh(new THREE.CylinderGeometry(0.06, 0.06, 1, 16), steel, [0, 0, 0], [1, 1, 1], [0, 0, Math.PI / 2]));
    for (const s of [-1, 1]) {
      g.add(mesh(new THREE.CylinderGeometry(0.28, 0.28, 0.16, 32), red, [0.36 * s, 0, 0], [1, 1, 1], [0, 0, Math.PI / 2]));
      g.add(mesh(new THREE.CylinderGeometry(0.2, 0.2, 0.12, 32), red, [0.5 * s, 0, 0], [1, 1, 1], [0, 0, Math.PI / 2]));
    }
    return g;
  },
  drop() {
    const pts = [];
    for (let i = 0; i <= 24; i++) {
      const a = (i / 24) * Math.PI;
      pts.push(new THREE.Vector2(Math.sin(a) * Math.sin(a / 2) ** 1.4 * 0.36, Math.cos(a) * 0.5));
    }
    return mesh(new THREE.LatheGeometry(pts, 32), mat(0x2f8dff, { roughness: 0.12, side: THREE.DoubleSide }));
  },
  book() {
    const g = new THREE.Group();
    g.add(
      mesh(new THREE.BoxGeometry(0.62, 0.8, 0.2), mat(0xfffaf0)),
      mesh(new THREE.BoxGeometry(0.68, 0.88, 0.05), mat(0x7a4dff), [0.02, 0, 0.12]),
      mesh(new THREE.BoxGeometry(0.68, 0.88, 0.05), mat(0x7a4dff), [0.02, 0, -0.12]),
      mesh(new THREE.BoxGeometry(0.05, 0.88, 0.29), mat(0x5f35dc), [-0.33, 0, 0]),
      mesh(new THREE.BoxGeometry(0.34, 0.07, 0.02), mat(0xffd84a), [0.04, 0.2, 0.15]),
    );
    return g;
  },
  moon() {
    const s = new THREE.Shape();
    s.absarc(0, 0, 0.44, 0.75, Math.PI * 2 - 0.75, false);
    s.absarc(0.24, 0, 0.32, Math.PI * 2 - 1.25, 1.25, true);
    return mesh(new THREE.ExtrudeGeometry(s, { depth: 0.12, bevelSize: 0.04, bevelThickness: 0.04, bevelSegments: 4 }), mat(0xffe066, { emissive: 0xffb800, emissiveIntensity: 0.25 }));
  },
  apple() {
    const g = new THREE.Group();
    g.add(
      mesh(ball, mat(0xff4455, { roughness: 0.25 }), [-0.1, 0, 0], [0.32, 0.35, 0.34]),
      mesh(ball, mat(0xff4455, { roughness: 0.25 }), [0.1, 0, 0], [0.32, 0.35, 0.34]),
      mesh(new THREE.CylinderGeometry(0.025, 0.035, 0.24, 8), mat(0x6b3f21), [0, 0.42, 0], [1, 1, 1], [0, 0, -0.2]),
      mesh(ball, mat(0x3fbf5f), [0.15, 0.46, 0], [0.16, 0.05, 0.09], [0, 0, 0.5]),
    );
    return g;
  },
};
const COLLECT = [[1, 'dumbbell'], [3, 'drop'], [5, 'apple'], [7, 'book'], [9, 'moon'], [11, 'dumbbell']];

export function createScene(canvas, { reducedMotion = false } = {}) {
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFShadowMap;

  const scene = new THREE.Scene();
  scene.fog = new THREE.Fog(0xff6f52, 13, 27);
  const camera = new THREE.PerspectiveCamera(38, 1, 0.1, 60);

  scene.add(new THREE.HemisphereLight(0xffffff, 0xffb088, 2.1));
  const sun = new THREE.DirectionalLight(0xffffff, 2.6);
  sun.castShadow = true;
  sun.shadow.mapSize.set(1024, 1024);
  Object.assign(sun.shadow.camera, { left: -6, right: 6, top: 6, bottom: -6, near: 1, far: 26 });
  sun.shadow.bias = -0.0004;
  sun.shadow.normalBias = 0.03;
  sun.shadow.radius = 5;
  scene.add(sun, sun.target);

  const place = (i) => new THREE.Vector3(Math.sin(i * TURN) * RADIUS, -i * DROP, Math.cos(i * TURN) * RADIUS);

  const slab = roundedSlab(2.15, 0.62, 2.0, 0.42);
  const cream = mat(CREAM, { roughness: 0.75 });
  const steps = [];
  const labels = [];
  for (let i = 0; i < STEPS; i++) {
    const g = new THREE.Group();
    g.position.copy(place(i));
    g.rotation.y = i * TURN;
    const rim = mat(gaugeColor((i + 3) / (STEPS + 2)).getHex(), { roughness: 0.5 });
    g.add(mesh(slab, cream));
    g.add(mesh(slab, rim, [0, -0.74, 0], [0.9, 0.42, 0.9]));
    const label = new THREE.Mesh(
      new THREE.PlaneGeometry(0.74, 0.74),
      new THREE.MeshBasicMaterial({ transparent: true, polygonOffset: true, polygonOffsetFactor: -2 }),
    );
    label.position.set(-0.52, -0.38, 1.085);
    g.add(label);
    labels.push(label);
    scene.add(g);
    steps.push(g);
  }

  const items = COLLECT.map(([i, kind]) => {
    const g = new THREE.Group();
    g.add(props[kind]());
    g.position.set(0.9, 1.0, 0.1);
    g.scale.setScalar(0.9);
    steps[i].add(g);
    return { g, i };
  });

  // The goal: the logo's gauge standing behind the last step.
  const goal = new THREE.Group();
  const SEGMENTS = 26;
  const segs = [];
  for (let i = 0; i < SEGMENTS; i++) {
    const a = Math.PI * 1.25 - (i / (SEGMENTS - 1)) * Math.PI * 1.5;
    const m = mat(CREAM);
    const seg = mesh(new THREE.CapsuleGeometry(0.11, 0.24, 6, 12), m, [Math.cos(a) * 1.95, Math.sin(a) * 1.95 + 1.5, -0.75], [1, 1, 1], [0, 0, a]);
    goal.add(seg);
    segs.push({ m, color: gaugeColor(i / (SEGMENTS - 1)).clone() });
  }
  steps[STEPS - 1].add(goal);

  // Loose confetti all the way down; it thickens at the goal.
  const COUNT = 170;
  const confetti = new THREE.InstancedMesh(new THREE.BoxGeometry(0.16, 0.16, 0.035), new THREE.MeshStandardMaterial({ roughness: 0.5 }), COUNT);
  const palette = ['#ffffff', '#ff4d5e', '#2f8dff', '#ffd84a', '#7a4dff', '#4fdcae', '#10141c'].map((c) => new THREE.Color(c));
  const rand = (() => { let s = 7; return () => ((s = (s * 16807) % 2147483647) / 2147483647); })();
  const bits = Array.from({ length: COUNT }, (_, i) => {
    confetti.setColorAt(i, palette[i % palette.length]);
    const atGoal = i > COUNT * 0.55;
    const t = atGoal ? STEPS - 1 : rand() * STEPS;
    const a = t * TURN + (rand() - 0.5) * (atGoal ? 1.4 : 2.4);
    const r = atGoal ? 2.5 + rand() * 5.5 : rand() < 0.75 ? 5.6 + rand() * 2 : rand() * 2;
    return {
      p: new THREE.Vector3(Math.sin(a) * r, -t * DROP + (rand() - 0.3) * 7, Math.cos(a) * r),
      spin: 0.4 + rand() * 1.4, phase: rand() * 6.28, size: 0.5 + rand() * 0.8, atGoal,
    };
  });
  confetti.frustumCulled = false;
  scene.add(confetti);

  const penguin = buildPenguin();
  penguin.group.scale.setScalar(0.92);
  scene.add(penguin.group);

  let target = 0;
  let at = 0;
  let pointer = { x: 0, y: 0 };
  let look = { x: 0, y: 0 };
  let last = performance.now();
  let visible = true;
  let frame = 0;
  const color = new THREE.Color();
  const dummy = new THREE.Object3D();
  const focus = new THREE.Vector3();

  function resize() {
    const w = canvas.clientWidth;
    const h = canvas.clientHeight;
    if (!w || !h) return;
    renderer.setSize(w, h, false);
    const wide = w > 820;
    camera.aspect = w / h;
    camera.fov = wide ? 36 : 46;
    // Shift the subject off-centre to leave room for the copy.
    if (wide) camera.setViewOffset(w, h, -w * 0.22, -h * 0.04, w, h);
    else camera.setViewOffset(w, h, 0, h * 0.2, w, h);
    camera.updateProjectionMatrix();
    if (!frame) render(performance.now());
  }

  function render(now) {
    const dt = Math.min((now - last) / 1000, 0.05);
    last = now;
    const t = reducedMotion ? 0 : now / 1000;
    at = reducedMotion ? target : at + (target - at) * (1 - Math.exp(-dt * 6));
    look.x += (pointer.x - look.x) * 0.06;
    look.y += (pointer.y - look.y) * 0.06;

    const s = at * (STEPS - 1);
    const i = Math.min(Math.floor(s), STEPS - 2);
    const f = s - i;
    // Rest on each step for a moment, then hop.
    const hop = THREE.MathUtils.smoothstep(f, 0.22, 0.78);
    const air = Math.sin(hop * Math.PI);
    const a = place(i);
    const b = place(i + 1);
    const p = penguin.group;
    const step = i + hop;
    p.position.lerpVectors(a, b, hop);
    p.position.y += air * 1.15 + 0.02;
    p.rotation.y = step * TURN + air * 0.7 + look.x * 0.3;
    p.rotation.z = -air * 0.12;
    const breathe = Math.sin(t * 2.4) * 0.012;
    p.scale.set(0.92 - air * 0.03, 0.92 * (1 + breathe + air * 0.08), 0.92 - air * 0.03);
    const party = THREE.MathUtils.smoothstep(at, 0.955, 1);
    penguin.arms.forEach((arm, k) => {
      const side = k ? 1 : -1;
      arm.rotation.z = side * (0.08 + air * 1.5 + party * (2.3 + Math.sin(t * 9) * 0.18));
    });
    penguin.head.rotation.set(-look.y * 0.22, look.x * 0.4, Math.sin(t * 1.2) * 0.03);
    const blink = t % 4.2 > 4.05 ? 0.1 : 1;
    penguin.eyes.forEach((e) => (e.scale.y = blink));

    items.forEach(({ g, i: k }) => {
      const gone = THREE.MathUtils.smoothstep(step, k - 0.35, k + 0.05);
      const pop = gone < 0.5 ? 1 + gone * 0.7 : (1 - gone) * 2.7;
      g.scale.setScalar(Math.max(0.0001, 0.9 * pop));
      g.position.y = 0.95 + Math.sin(t * 1.7 + k) * 0.08 + gone * 1.2;
      g.rotation.y = t * 0.9 + k;
    });
    steps.forEach((g, k) => (g.position.y = -k * DROP - 0.13 * Math.max(0, 1 - Math.abs(step - k) * 2) * (1 - air)));

    segs.forEach(({ m, color: c }, k) => {
      const lit = THREE.MathUtils.smoothstep(at * 1.12 - 0.1, k / SEGMENTS - 0.05, k / SEGMENTS);
      m.color.set(CREAM).lerp(c, lit);
      m.emissive.copy(c).multiplyScalar(lit * 0.25);
    });

    bits.forEach((bit, k) => {
      dummy.position.copy(bit.p);
      dummy.position.y += Math.sin(t * bit.spin + bit.phase) * 0.35;
      dummy.rotation.set(t * bit.spin + bit.phase, t * bit.spin * 0.7, bit.phase);
      dummy.scale.setScalar(bit.size * (bit.atGoal ? party * 1.3 + 0.0001 : 1));
      dummy.updateMatrix();
      confetti.setMatrixAt(k, dummy.matrix);
    });
    confetti.instanceMatrix.needsUpdate = true;

    const ang = step * TURN + 0.22 + look.x * 0.1;
    const dist = 12.4 + party * 1.4;
    const y = -step * DROP;
    camera.position.set(Math.sin(ang) * dist, y + 3.1 - look.y * 0.5, Math.cos(ang) * dist);
    focus.set(Math.sin(step * TURN) * (RADIUS - 0.8), y + 0.55 + party * 0.5, Math.cos(step * TURN) * (RADIUS - 0.8));
    camera.lookAt(focus);
    sun.position.set(Math.sin(ang + 0.7) * 9, y + 11, Math.cos(ang + 0.7) * 9);
    sun.target.position.set(focus.x, y, focus.z);

    scene.fog.color.copy(gaugeColor(at, color));
    renderer.render(scene, camera);
  }

  function loop(now) {
    frame = 0;
    render(now);
    if (visible && !document.hidden && !reducedMotion) frame = requestAnimationFrame(loop);
  }
  const wake = () => {
    if (frame || document.hidden) return;
    last = performance.now();
    frame = requestAnimationFrame(loop);
  };

  new ResizeObserver(resize).observe(canvas);
  document.addEventListener('visibilitychange', wake);
  resize();
  wake();

  return {
    setRange(from, to) {
      labels.forEach((label, i) => {
        label.material.map?.dispose();
        label.material.map = numeralTexture(String(Math.round(from + ((to - from) * i) / (STEPS - 1))));
        label.material.needsUpdate = true;
      });
      wake();
    },
    setProgress(p) { target = Math.min(Math.max(p, 0), 1); if (reducedMotion) wake(); },
    setPointer(x, y) { pointer = { x, y }; },
    setVisible(v) { visible = v; if (v) wake(); },
  };
}
