// The parts of the animations that older browsers, such as iOS 16, can't do in CSS alone.
// Nothing is hidden until this runs, and with reduced motion style.css ignores all of it.
const calm = matchMedia('(prefers-reduced-motion: reduce)');
const clamp = (x) => Math.min(1, Math.max(0, x));

// Calls frame(seconds) until it returns false. A new run on the same element replaces the old one.
const runs = new WeakMap();
function run(el, frame) {
  const id = {};
  runs.set(el, id);
  let start;
  const step = (now) => {
    start ??= now;
    if (runs.get(el) === id && frame((now - start) / 1000) !== false) requestAnimationFrame(step);
  };
  requestAnimationFrame(step);
}

// Setup: when each step starts and how long it is busy, in seconds
const times = [[0.6, 0.7], [1.3, 0.8], [2.1, 3], [5.1, 0.7]];
function setup(list, on) {
  const draw = (t) => {
    [...list.children].forEach((step, i) => {
      const p = clamp((t - times[i][0]) / times[i][1]);
      step.style.setProperty('--p', p);
      step.style.setProperty('--s', p * times[i][1]);
      step.style.setProperty('--w', `${step.querySelector('.text').clientWidth}px`);
      step.classList.toggle('finished', p === 1);
    });
    return on && t < 6;
  };
  draw(0);
  run(list, draw);
}

// Sections and lists come in once they are 100px into the screen
const steps = document.querySelector('.steps');
const seen = new IntersectionObserver((entries) => {
  for (const { target, isIntersecting, boundingClientRect } of entries) {
    const on = isIntersecting || boundingClientRect.top < 0;
    if (target === steps && on !== target.classList.contains('seen')) setup(target, on);
    target.classList.toggle('seen', on);
  }
}, { rootMargin: '0px 0px -100px' });
document.querySelectorAll('section:not(.hero), section:not(.hero) > .tiles').forEach((el) => seen.observe(el));
document.documentElement.classList.add('reveal');

// The menu marks the section in the middle of the screen. One without a menu entry counts to the entry before it.
const links = [...document.querySelectorAll('nav a')];
const entry = new Map();
let last;
const middle = new IntersectionObserver((entries) => {
  const now = entries.find((e) => e.isIntersecting);
  if (!now) return;
  for (const link of links) {
    if (link === entry.get(now.target)) link.setAttribute('aria-current', 'true');
    else link.removeAttribute('aria-current');
  }
}, { rootMargin: '-50% 0px -50% 0px' });
document.querySelectorAll('section').forEach((section) => {
  last = links.find((link) => link.hash === `#${section.id}`) ?? last;
  entry.set(section, last);
  middle.observe(section);
});

// Before iOS 16.4 a transition can't move --t, so the waves of the power button need help
if (!CSS.registerProperty) {
  document.querySelector('.power input').addEventListener('change', ({ target }) => {
    document.querySelectorAll('.wave, .glow').forEach((el) => {
      const i = Number(el.style.getPropertyValue('--i'));
      const [delay, length] = target.checked ? [i * 0.21, 1.08] : [i * 0.06, 0.62];
      run(el, (t) => {
        const x = clamp((t - delay) / length);
        el.style.setProperty('--t', target.checked ? 1 - (1 - x) ** 3 : 1 - x * x * (3 - 2 * x));
        return x < 1;
      });
    });
  });
}

// Answers unfold and fold, where CSS can't do it
if (!CSS.supports('selector(::details-content)')) {
  document.querySelectorAll('details').forEach((box) => {
    const summary = box.querySelector('summary');
    let moving;
    summary.addEventListener('click', (event) => {
      if (calm.matches) return;
      event.preventDefault();
      const from = box.offsetHeight;
      moving?.cancel();
      const closing = box.open && !box.classList.contains('closing');
      box.classList.toggle('closing', closing);
      box.open = true;
      const to = closing ? summary.offsetHeight : box.offsetHeight;
      moving = box.animate({ height: [`${from}px`, `${to}px`] }, { duration: 300, easing: 'cubic-bezier(.2, 0, 0, 1)' });
      moving.onfinish = () => {
        if (closing) box.open = false;
        box.classList.remove('closing');
      };
    });
  });
}
