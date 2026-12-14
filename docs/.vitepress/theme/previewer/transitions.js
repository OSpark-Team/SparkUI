import { defineComponent, h, Transition, TransitionGroup } from 'vue';
import { len } from './runtime.js';

// Interpreted ArkUI effect chains describe the hidden endpoint of a CSS transition.
function effect(transform = '', opacity = 1) {
  return { transform, opacity, combine(other) {
    return effect([transform, other.transform].filter(Boolean).join(' '), Math.min(opacity, other.opacity));
  } };
}

export const transitionEffect = {
  OPACITY: effect('', 0),
  rotate: a => effect('rotate(' + a.angle + 'deg)'),
  scale: a => effect('scale(' + (a.x ?? 1) + ', ' + (a.y ?? 1) + ')'),
  translate: a => effect('translate(' + len(a.x ?? 0) + ', ' + len(a.y ?? 0) + ')')
};

function endpoint(o, entering, direction) {
  const custom = entering ? o.enterEffect : o.leaveEffect;
  const result = custom?.({ direction: direction < 0 ? 'back' : 'forward' });
  if (result?.transform || result?.opacity !== undefined) return result;
  const name = o.name ?? 'fade';
  if (name === 'scale' || name === 'zoom' || name === 'shared-axis-z' || name === 'fade-through') {
    const larger = name === 'zoom' || (name === 'shared-axis-z' && entering !== (direction > 0));
    return effect(larger ? 'scale(1.08)' : 'scale(.92)', 0);
  }
  if (name.startsWith('slide-') || name.startsWith('shared-axis-')) {
    const axis = /up|down|-y$/.test(name) ? 'Y' : 'X';
    const sign = (/right|down/.test(name) ? -1 : 1) * (entering ? 1 : -1) * direction;
    return effect('translate' + axis + '(calc(' + sign + ' * ' + len(o.distance ?? 32) + '))', 0);
  }
  return effect('', 0);
}

const Motion = defineComponent({
  props: ['n'],
  setup(props) {
    const history = [];
    let previousIndex, direction = 1;
    return () => {
      const n = props.n, o = n.props;
      const group = n.name === 'STransitionGroup';
      const toggle = n.name === 'STransition';
      if (!group && !toggle && history.at(-1) !== o.current) {
        const index = o.index ?? o.order?.indexOf(o.current);
        const seen = history.indexOf(o.current);
        direction = (index != null ? index < previousIndex : seen >= 0) ? -1 : 1;
        previousIndex = index;
        if (seen >= 0) history.splice(seen);
        history.push(o.current);
      }
      const before = (el, entering) => {
        const hidden = endpoint(o, entering, direction);
        el.style.setProperty('--ark-hidden-transform', hidden.transform || 'none');
        el.style.setProperty('--ark-hidden-opacity', hidden.opacity);
        (entering ? o.onBeforeEnter : o.onBeforeLeave)?.(el.dataset.key);
      };
      const hooks = {
        name: 'ark-motion', appear: !!o.appear,
        onBeforeEnter: el => before(el, true), onBeforeLeave: el => before(el, false),
        onAfterEnter: el => o.onAfterEnter?.(el.dataset.key),
        onAfterLeave: el => o.onAfterLeave?.(el.dataset.key)
      };
      const style = { ...n.style, '--ark-duration': o.name === 'none' ? '0ms' : (o.duration ?? 260) + 'ms',
        '--ark-ease': /^spring/.test(o.ease) ? 'cubic-bezier(.2,.9,.3,1.15)' : o.ease || 'ease-out' };
      const pane = (key, content) => h('div', { class: 'ark-motion-pane', key, 'data-key': key }, content);
      if (group) {
        return h(TransitionGroup, { ...hooks, tag: 'div', class: 'ark-motion-list', style: { ...style, gap: len(o.gap ?? 0) } },
          () => (o.items ?? []).map((key, i) => pane(key, n.slots.itemBuilder?.(key, i))));
      }
      return h('div', { class: 'ark-motion-stage', style }, [
        h(Transition, { ...hooks, mode: o.mode === 'default' ? undefined : o.mode }, () => toggle ?
          (o.show ? pane('content', n.children()) : null) : pane(o.current, n.slots.pageBuilder?.(o.current)))
      ]);
    };
  }
});

export const motionPreview = n => h(Motion, { n });
