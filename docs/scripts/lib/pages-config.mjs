// Page-level configuration for generated component pages.

/** Gallery nav ids covered by the hand-written guides (docs/guide, docs/en/guide). */
export const GUIDE_PAGE_IDS = ['intro', 'theming', 'responsive', 'layout'];

/**
 * Structs documented on a page when they don't simply live in components/<id> or blocks/<id>.
 * Only structs exported from library/Index.ets are shown.
 */
export const PAGE_EXTRA_STRUCTS = {
  icons: ['SIcon'],
  code: ['SCodeBlock'],
  separator: ['SSeparator', 'SKbd', 'SKbdGroup'],
  skeleton: ['SSkeleton', 'SSpinner'],
  input: ['SInput', 'SLabel'],
  toggle: ['SToggle', 'SToggleGroup', 'SToggleGroupItem'],
  calendar: ['SCalendar', 'SRangeCalendar'],
  'date-picker': ['SDatePicker', 'SDateRangePicker'],
  'time-picker': ['STimePicker'],
  'time-range-picker': ['STimeRangePicker'],
  'dashboard-grid': ['SDashboardGrid', 'SDashboardTile'],
  'card-board': ['SCardBoard'],
  charts: ['SChartContainer', 'SChartLegend', 'SChartTooltipCard', 'SChartEmpty', 'SSparkline'],
  'area-chart': ['SAreaChart'],
  'bar-chart': ['SBarChart'],
  'line-chart': ['SLineChart'],
  'pie-chart': ['SPieChart', 'SDonutChart'],
  'radar-chart': ['SRadarChart'],
  'radial-chart': ['SRadialChart'],
  toast: ['SToastSlot']
};

/**
 * Demos shown as code only (no web preview), keyed by gallery doc struct. `demos` is 'all' or a list of demo
 * indices within the doc. Use this for demos the web cannot reproduce faithfully — animation-centric demos,
 * window chrome and other platform features — instead of growing imitations in the previewer.
 * `zh` / `en` is the note shown under the page lead.
 */
export const CODE_ONLY = {
  CardBoardDoc: {
    demos: [],
    zh: '在 Gallery 的 Blocks → Card Board 中体验。长按任意卡片进入整组编辑，可用 editing 双向绑定状态。可从 catalog 添加卡片或点减号移除。横滑移除需开启 swipeToDismiss。传入 onResize 可启用拖边缩放，拖角可同时调整宽高。editBorderColor 控制编辑边框颜色。sizePresets 数组中的 full 控制半宽或整行，heightScale 是相对于 cardHeight 的高度倍数。松手时在 onResize 中将吸附后的两个值写回对应卡片。',
    en: 'Try Blocks → Card Board in Gallery. Long press to edit all cards. Bind editing for external control. Use catalog for additions, swipeToDismiss for swipes, and onResize for edge and corner dragging. Each sizePresets entry uses full for half or full width and heightScale as a multiple of cardHeight. Apply both values to the resized item on release.'
  },
  TransitionDoc: {
    demos: [],
    zh: '网页使用浏览器动画模拟过渡，弹簧曲线和系统动效设置请以设备为准。',
    en: 'The browser approximates transitions. Check spring timing and system motion settings on device.'
  },
  TitleBarDoc: {
    demos: [2],
    reason: 'binding a HarmonyOS window requires a native host',
    zh: '预览中的标题栏按钮只报告操作，不会控制浏览器窗口。系统窗口绑定示例仅展示代码。',
    en: 'Caption buttons report actions inside the preview. The native window setup example is code only.'
  }
};

/** True when demo `index` of gallery doc `docName` is code only. */
export function isCodeOnly(docName, index) {
  const c = CODE_ONLY[docName];
  return !!c && (c.demos === 'all' || c.demos.includes(index));
}

const API_EN = {
  title: 'API',
  note: 'Extracted from the <code>@Param</code> / <code>@Event</code> / <code>@BuilderParam</code> declarations in the library sources.',
  props: 'Prop',
  events: 'Event',
  type: 'Type',
  default: 'Default',
  description: 'Description',
  required: 'required',
  bindTitle: 'Supports two-way binding with the !! syntax',
  slots: 'Slots',
  childrenSlot: 'children (trailing closure)',
  none: 'No props.'
};

const API_ZH = {
  title: 'API',
  note: '从组件库源码中的 <code>@Param</code> / <code>@Event</code> / <code>@BuilderParam</code> 声明自动提取。',
  props: '属性',
  events: '事件',
  type: '类型',
  default: '默认值',
  description: '说明',
  required: '必填',
  bindTitle: '支持 !! 双向绑定',
  slots: '插槽',
  childrenSlot: '子组件（尾随闭包）',
  none: '无属性。'
};

/** zh is the root locale, en lives under /en/. */
export const LOCALES = [
  {
    code: 'zh',
    dir: '.',
    prefix: '/',
    api: API_ZH,
    usage: '基础用法',
    overview: { title: '组件总览', lead: '所有组件按画廊（gallery）的分组排列。示例附带可交互的网页近似预览与 ArkTS 源码；少数无法在网页上还原的示例（过渡动画、窗口标题栏）只展示代码。' }
  },
  {
    code: 'en',
    dir: 'en',
    prefix: '/en/',
    api: API_EN,
    usage: 'Usage',
    overview: {
      title: 'Components',
      lead: 'Every component, grouped like the gallery app. Examples come with an approximate interactive web preview and their ArkTS source; the few that the web cannot reproduce (transition animations, the window title bar) show code only.'
    }
  }
];
