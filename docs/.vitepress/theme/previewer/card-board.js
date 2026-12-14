import { computed, defineComponent, h, onBeforeUnmount, ref, shallowRef } from 'vue';
import { color } from './runtime.js';
import { boardSlots, boardTarget, boardMove, boardEdges, boardMagnet, boardSnap, boardDismiss,
  boardVisibleHeight } from '../../generated/board-layout.js';

const defaults = [{ full: false, heightScale: 1 }, { full: true, heightScale: 1 }];
const px = v => v + 'px';

export function cardBoard(useWidth, useControlled, button) {
  return defineComponent({
    name: 'SCardBoard',
    props: ['n'],
    setup(props) {
      const { el, width } = useWidth();
      const [editing, setEditing] = useControlled(props, 'editing', 'defaultEditing', false, ['$editing']);
      const scroll = ref(0);
      const gesture = shallowRef(null);
      const options = () => props.n.props;
      const items = () => Array.isArray(options().items) ? options().items : [];
      const base = () => options().cardHeight ?? 156;
      const gap = () => options().gap ?? 12;
      const presets = () => options().sizePresets ?? defaults;
      const layout = list => boardSlots(list, width.value || 560, base(), gap());
      const slots = computed(() => layout(items()));
      let timer;
      function cancel() {
        clearTimeout(timer);
        gesture.value = null;
      }
      onBeforeUnmount(cancel);

      function begin(g) {
        const s = slots.value[g.index];
        const edges = boardEdges(g.x, g.y, s.width, s.height);
        const resize = options().onResize && presets().length && (edges.x || edges.y);
        if (!editing.value) setEditing(true);
        gesture.value = { ...g, mode: resize ? 'resize' : 'move', edges, to: g.index, snap: -1 };
      }

      function down(e, index) {
        if (e.button !== 0 || !e.isPrimary || e.target.closest('button,input,a,select,textarea')) return;
        const box = e.currentTarget.getBoundingClientRect();
        const g = { index, pointer: e.pointerId, x: e.clientX - box.left, y: e.clientY - box.top,
          startX: e.clientX, startY: e.clientY, dx: 0, dy: 0, mode: 'wait', top: el.value.scrollTop, time: e.timeStamp };
        e.currentTarget.setPointerCapture(e.pointerId);
        gesture.value = g;
        if (editing.value) begin(g);
        else timer = setTimeout(() => begin(g), 350);
      }

      function update(e) {
        const g = gesture.value;
        if (!g || g.pointer !== e.pointerId) return;
        const dx = e.clientX - g.startX, dy = e.clientY - g.startY;
        const s = slots.value[g.index];
        let mode = g.mode;
        if (mode === 'wait') {
          if (Math.hypot(dx, dy) < 6) return;
          clearTimeout(timer);
          mode = options().swipeToDismiss && Math.abs(dx) > Math.abs(dy) ? 'swipe' : 'scroll';
        }
        const next = { ...g, dx, dy, mode };
        if (mode === 'scroll') el.value.scrollTop = g.top - dy;
        if (mode === 'move') {
          const hit = boardTarget(slots.value, s.x + s.width / 2 + dx, s.y + s.height / 2 + dy,
            items()[g.index].full ? g.index : -1);
          if (hit >= 0) next.to = hit;
        }
        if (mode === 'resize') {
          next.w = s.width + dx * g.edges.x;
          next.h = s.height + dy * g.edges.y;
          next.snap = boardSnap(presets(), g.snap, next.w, next.h, (width.value - gap()) / 2, width.value, base());
        }
        gesture.value = next;
      }

      function finish(e) {
        const g = gesture.value;
        if (!g || g.pointer !== e.pointerId) return;
        cancel();
        const list = items(), o = options();
        if (g.mode === 'move' && g.to !== g.index) o.onChange?.(boardMove(list, g.index, g.to));
        if (g.mode === 'resize' && g.snap >= 0) o.onResize?.(list[g.index], presets()[g.snap]);
        if (g.mode === 'swipe' && boardDismiss(g.dx, 1000 * g.dx / Math.max(1, e.timeStamp - g.time),
          slots.value[g.index].width)) o.onChange?.(list.filter((_, i) => i !== g.index));
      }

      return () => {
        const o = options(), list = items(), g = gesture.value;
        let preview = slots.value;
        if (g?.mode === 'move') {
          preview = boardMove(layout(boardMove(list, g.index, g.to)), g.to, g.index);
        } else if (g?.mode === 'resize' && g.snap >= 0) {
          preview = layout(list.map((item, i) => i === g.index ? { ...item, ...presets()[g.snap] } : item));
        }
        const cards = list.map((item, i) => {
          const active = g?.index === i && ['move', 'resize', 'swipe'].includes(g.mode);
          let { x, y, width: w, height: h0 } = active ? slots.value[i] : preview[i];
          let opacity = 1;
          if (active && g.mode === 'resize' && g.snap >= 0) {
            const w1 = boardMagnet(Math.max(80, Math.min(width.value, g.w)), preview[i].width);
            const h1 = boardMagnet(Math.max(64, g.h), preview[i].height);
            if (g.edges.x < 0) x += w - w1;
            if (g.edges.y < 0) y += h0 - h1;
            w = w1;
            h0 = h1;
          } else if (active && g.mode === 'move') {
            x += g.dx;
            y += g.dy;
            opacity = .87;
          } else if (active && g.mode === 'swipe') {
            x += g.dx;
            opacity = Math.max(0, 1 - Math.abs(g.dx) / w);
          }
          const visible = active ? h0 : boardVisibleHeight(y - scroll.value, h0);
          const style = { left: px(x), top: px(y + h0 - visible), width: px(w), height: px(visible),
            opacity: opacity * Math.min(1, visible / 36), zIndex: active ? 2 : 0,
            borderColor: editing.value ? color(o.editBorderColor ?? '#5682D9') : 'transparent' };
          return h('div', { key: item.id, class: ['ark-board-card', { active }], style,
            onPointerdown: e => down(e, i), onPointermove: update, onPointerup: finish,
            onLostpointercapture: cancel, onPointercancel: cancel, onContextmenu: e => e.preventDefault() }, [
            h('div', { class: 'ark-board-heading' }, [
              h('span', String(item.title ?? '')),
              editing.value ? h('button', { 'aria-label': 'Remove ' + item.title,
                onClick: () => o.onChange?.(list.filter(v => v.id !== item.id)) }, '−') : null
            ]),
            h('div', { class: 'ark-board-clip', style: { opacity: Math.max(0, Math.min(1, (visible - 36) / 32)) } },
              h('div', { class: 'ark-board-body', style: { height: px(h0 - 42), transform: 'translateY(' + px(visible - h0) + ')' } },
                props.n.slots.body?.(item)))
          ]);
        });
        if (g?.mode === 'move' || g?.mode === 'resize') {
          const p = preview[g.index];
          cards.push(h('div', { class: 'ark-board-target', style: {
            left: px(p.x), top: px(p.y), width: px(p.width), height: px(p.height) } }));
        }
        const tools = [];
        if (editing.value) {
          if (o.editing === undefined) tools.push(button('Done', () => setEditing(false)));
          for (const item of o.catalog ?? []) {
            if (!list.some(v => v.id === item.id)) tools.push(button('+ ' + item.title, () => {
              el.value.scrollTop = 0;
              o.onChange?.([item, ...list]);
            }));
          }
        }
        return h('div', { class: ['ark-board', { editing: editing.value }], style: props.n.style, ...props.n.events }, [
          h('div', { class: 'ark-board-scroll', ref: el, onScroll: e => { scroll.value = e.target.scrollTop; } },
            h('div', { class: 'ark-board-plane', style: { height: px(Math.max(0, ...slots.value.map(s => s.y + s.height))) } }, cards)),
          tools.length ? h('div', { class: 'ark-board-tools' }, tools) : null
        ]);
      };
    }
  });
}
