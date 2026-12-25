<template>
  <div class="mb-4 flex flex-col items-center">
    <svg
      viewBox="-4 -4 8 8"
      role="img"
      aria-label="The CTT logo in cubes, drag to turn"
      class="h-80 w-full cursor-grab touch-pan-y active:cursor-grabbing"
      @pointerdown="grab"
      @pointermove="drag"
      @dblclick="turn('3d')"
    >
      <path v-for="(face, i) in faces" :key="i" :d="face.d" :style="{ fill: face.fill }" />
    </svg>
    <div role="group" aria-label="View">
      <button
        v-for="[name, label] in [['top', 'Top'], ['3d', '3D']]"
        :key="name"
        :aria-pressed="view === name"
        class="cursor-pointer rounded-full px-4 py-1 text-sm text-dim aria-pressed:bg-line aria-pressed:text-strong"
        @click="turn(name!)"
      >
        {{ label }}
      </button>
    </div>
  </div>
</template>
<script setup lang="ts">
type Vector = [number, number, number];
type Turn = { axis: Vector, w: number };

// The logo, each column a step lower to the right and to the front.
const cubes = ["tttt", "tTtT", "TTTT"].flatMap((row, y) => [...row].map((letter, x) => ({
  center: [x - 1.5, 2.5 - x - y, y - 1] as Vector,
  colors: letter === "t" ? ["#f9465b", "#f9465b"] : ["#161616", "#ffffff"]
})));

// Each face of a cube: the way it looks, and two sides of it.
const sides: Vector[][] = [[1, 0, 0], [0, 1, 0], [0, 0, 1]].flatMap(([x, y, z]) =>
  [1, -1].map(way => [[x! * way, y! * way, z! * way], [y!, z!, x!], [z!, x!, y!]] as Vector[]));

const views: Record<string, Turn> = {
  "top": about([1, 0, 0], Math.PI / 2),
  "3d": after(about([1, 0, 0], Math.asin(1 / Math.sqrt(3))), about([0, 1, 0], -Math.PI / 4))
};

const view = ref("3d");
const turned = shallowRef(views["3d"]!);
let frame = 0;

// The farthest cube is drawn first, and of each only the faces looking here.
// Depths are rounded, for the server and the browser to order equal ones alike.
const faces = computed(() => {
  const seen = sides
    .map(side => side.map(vector => rotate(vector, turned.value)) as [Vector, Vector, Vector])
    .filter(([normal]) => normal[2] > 0.001);

  return cubes
    .map(({ center, colors }) => ({ center: rotate(center, turned.value), colors }))
    .sort((a, b) => Math.round(1000 * (a.center[2] - b.center[2])))
    .flatMap(({ center, colors }) => seen.map(([normal, a, b]) => ({
      d: `M${[[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([i, j]) =>
        [0, 1].map(k => (center[k]! + 0.4875 * (normal[k]! + i! * a[k]! + j! * b[k]!)) * (k ? -1 : 1))
          .map(n => n.toFixed(3)).join(" ")).join("L")}z`,
      fill: `light-dark(${colors.map(color => shade(color, normal)).join()})`
    })));
});

function grab(event: PointerEvent) {
  cancelAnimationFrame(frame);
  (event.currentTarget as Element).setPointerCapture(event.pointerId);
  view.value = "";
}

function drag(event: PointerEvent) {
  const stage = event.currentTarget as Element;
  if (!stage.hasPointerCapture(event.pointerId)) { return; }

  const angle = Math.PI * 1.6 / Math.min(stage.clientWidth, stage.clientHeight);
  const across = about([0, 1, 0], event.movementX * angle);
  const down = about([1, 0, 0], event.movementY * angle);
  turned.value = after(down, after(across, turned.value));
}

function turn(name: string) {
  cancelAnimationFrame(frame);
  view.value = name;
  const from = turned.value;
  const start = performance.now();
  const length = matchMedia("(prefers-reduced-motion: reduce)").matches ? 0 : 900;
  const step = (now: number) => {
    const time = length ? Math.min(1, Math.max(0, now - start) / length) : 1;
    turned.value = between(from, views[name]!, time * time * (3 - 2 * time));
    if (time < 1) { frame = requestAnimationFrame(step); }
  };
  frame = requestAnimationFrame(step);
}

onBeforeUnmount(() => cancelAnimationFrame(frame));

// Soft light from everywhere, stronger from above, and two gentle fills.
function shade(color: string, normal: Vector) {
  const light = 0.85 * (0.71 + 0.29 * normal[1])
    + 0.45 * Math.max(0, dot(normal, [-0.37, 0.56, 0.74]))
    + 0.25 * Math.max(0, dot(normal, [0.73, 0.49, 0.49]));

  return `rgb(${[1, 3, 5].map(i => 255 * Math.min(1, (parseInt(color.slice(i, i + 2), 16) / 255) * light ** (1 / 2.2)))
    .map(Math.round).join(" ")})`;
}

// Turns are quaternions.
function about(axis: Vector, angle: number): Turn {
  return { axis: scale(axis, Math.sin(angle / 2)), w: Math.cos(angle / 2) };
}

function after(b: Turn, a: Turn): Turn {
  return {
    axis: add(add(scale(a.axis, b.w), scale(b.axis, a.w)), cross(b.axis, a.axis)),
    w: b.w * a.w - dot(b.axis, a.axis)
  };
}

function between(a: Turn, b: Turn, time: number): Turn {
  const cos = dot(a.axis, b.axis) + a.w * b.w;
  const angle = Math.acos(Math.min(1, Math.abs(cos)));
  if (angle < 0.001) { return b; }

  const from = Math.sin((1 - time) * angle) / Math.sin(angle);
  const to = Math.sin(time * angle) / Math.sin(angle) * (cos < 0 ? -1 : 1);

  return { axis: add(scale(a.axis, from), scale(b.axis, to)), w: a.w * from + b.w * to };
}

function rotate(vector: Vector, { axis, w }: Turn): Vector {
  const side = scale(cross(axis, vector), 2);

  return add(add(vector, scale(side, w)), cross(axis, side));
}

function add(a: Vector, b: Vector): Vector { return [a[0] + b[0], a[1] + b[1], a[2] + b[2]]; }

function scale(a: Vector, by: number): Vector { return [a[0] * by, a[1] * by, a[2] * by]; }

function dot(a: Vector, b: Vector) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }

function cross(a: Vector, b: Vector): Vector {
  return [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
}
</script>
