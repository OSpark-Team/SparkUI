import { describe, it, expect } from '@ohos/hypium';
import { boardEdges, boardSnap, boardMagnet, CardBoardSize, boardDismiss, boardMove, boardSlots, boardTarget, boardVisibleHeight, CardBoardItem }
  from '../main/ets/blocks/dashboard/CardBoardLayout';
import {
  SIDEBAR_WIDTH, SIDEBAR_WIDTH_ICON, SIDEBAR_WIDTH_MOBILE, sparkListDetailWide, sparkListPaneWidth,
  sparkSidebarDockWidth, sparkSidebarIsMobile, sparkSidebarSheetWidth, sparkSupportingWide, sparkTopbarCondensed,
  sparkTopbarHeight, sparkSidebarDefaultPolicy, sparkSidebarRailPolicy, sparkSidebarRowWidth, SparkSidebarLayoutInput,
  SparkSidebarLayoutPolicy, sparkListDetailDefaultPolicy, sparkSupportingDefaultPolicy, SparkSplitInput
} from '../main/ets/blocks/BlocksLogic';

function sidebarInput(width: number): SparkSidebarLayoutInput {
  const i: SparkSidebarLayoutInput = {
    containerWidth: width,
    sidebarWidth: 256,
    railWidth: SIDEBAR_WIDTH_ICON,
    minInsetWidth: 360,
    collapsible: 'icon'
  };
  return i;
}

export default function blocksTest() {
  describe('Blocks', () => {
    it('board_wraps_full_rows_and_reorders_without_mutating_input', 0, () => {
      const cards: CardBoardItem[] = [
        { id: 'a', title: 'A' }, { id: 'b', title: 'B', full: true }, { id: 'c', title: 'C' }
      ];
      const slots = boardSlots(cards, 410, 150, 10);
      expect(slots[1].y).assertEqual(160);
      expect(slots[1].width).assertEqual(410);
      expect(boardTarget(slots, 300, 80)).assertEqual(-1);
      expect(boardTarget(slots, 300, 170)).assertEqual(1);
      const moved = boardMove(cards, 2, 0);
      expect(cards[0].id).assertEqual('a');
      expect(moved[0].id).assertEqual('c');
      const paired = boardSlots(moved, 410, 150, 10);
      expect(paired[1].x).assertEqual(210);
      expect(boardTarget(paired, 205, 75, 2)).assertEqual(0);
      const first = boardSlots(boardMove(moved, 2, 0), 410, 150, 10);
      expect(boardTarget(first, 205, 235, 0)).assertEqual(2);
    });
    it('board_edges_lock_axes_and_leave_center_for_moving', 0, () => {
      expect(boardEdges(2, 90, 220, 150).x).assertEqual(-1);
      expect(boardEdges(212, 90, 220, 150).x).assertEqual(1);
      expect(boardEdges(120, 4, 220, 150).y).assertEqual(-1);
      expect(boardEdges(217, 149, 220, 150).y).assertEqual(1);
      expect(boardEdges(120, 90, 220, 150).x).assertEqual(0);
      expect(boardEdges(120, 90, 220, 150).y).assertEqual(0);
    });
    it('board_preset_hysteresis_and_mixed_heights', 0, () => {
      const presets: CardBoardSize[] = [
        { full: false, heightScale: 1 }, { full: true, heightScale: 1 }, { full: true, heightScale: 2 }
      ];
      expect(boardSnap(presets, 0, 309, 150, 200, 410, 150)).assertEqual(0);
      expect(boardSnap(presets, 0, 320, 150, 200, 410, 150)).assertEqual(1);
      expect(boardSnap(presets, 1, 410, 260, 200, 410, 150)).assertEqual(2);
      expect(boardMagnet(212, 200)).assertEqual(203);
      const slots = boardSlots([{ id: 'a', title: 'A', heightScale: 2 }, { id: 'b', title: 'B' },
        { id: 'c', title: 'C' }], 410, 150, 10);
      expect(slots[2].y).assertEqual(310);
      expect(boardTarget(slots, 100, 275)).assertEqual(0);
      expect(boardTarget(slots, 300, 275)).assertEqual(-1);
    });
    it('board_collapse_and_directional_swipe', 0, () => {
      expect(boardVisibleHeight(25, 150)).assertEqual(150);
      expect(boardVisibleHeight(-120, 150)).assertEqual(30);
      expect(boardVisibleHeight(-180, 150)).assertEqual(0);
      expect(boardDismiss(-95, 0, 200)).assertTrue();
      expect(boardDismiss(20, 900, 200)).assertTrue();
      expect(boardDismiss(20, -900, 200)).assertFalse();
      expect(boardDismiss(10, 950, 200)).assertFalse();
    });
    it('sidebar_dock_width_expanded', 0, () => {
      expect(sparkSidebarDockWidth(true, 'icon', 'sidebar', SIDEBAR_WIDTH)).assertEqual(256);
      expect(sparkSidebarDockWidth(true, 'offcanvas', 'floating', 300)).assertEqual(300);
    });
    it('sidebar_dock_width_icon_rail', 0, () => {
      expect(sparkSidebarDockWidth(false, 'icon', 'sidebar', SIDEBAR_WIDTH)).assertEqual(SIDEBAR_WIDTH_ICON);
      // floating / inset keep the 8 vp frame on both sides (shadcn 3rem + spacing*4)
      expect(sparkSidebarDockWidth(false, 'icon', 'floating', SIDEBAR_WIDTH)).assertEqual(64);
      expect(sparkSidebarDockWidth(false, 'icon', 'inset', SIDEBAR_WIDTH)).assertEqual(64);
    });
    it('sidebar_dock_width_offcanvas_and_none', 0, () => {
      expect(sparkSidebarDockWidth(false, 'offcanvas', 'sidebar', SIDEBAR_WIDTH)).assertEqual(0);
      expect(sparkSidebarDockWidth(false, 'none', 'sidebar', SIDEBAR_WIDTH)).assertEqual(SIDEBAR_WIDTH);
    });
    it('sidebar_mobile_switch', 0, () => {
      expect(sparkSidebarIsMobile(0, 256, 360, 'icon')).assertFalse();
      expect(sparkSidebarIsMobile(400, 256, 360, 'icon')).assertTrue();
      expect(sparkSidebarIsMobile(615, 256, 360, 'offcanvas')).assertTrue();
      expect(sparkSidebarIsMobile(616, 256, 360, 'offcanvas')).assertFalse();
      // a static sidebar never turns into a sheet (shadcn collapsible="none")
      expect(sparkSidebarIsMobile(320, 256, 360, 'none')).assertFalse();
    });
    it('sidebar_sheet_width', 0, () => {
      expect(sparkSidebarSheetWidth(0, SIDEBAR_WIDTH_MOBILE)).assertEqual(288);
      expect(sparkSidebarSheetWidth(1000, SIDEBAR_WIDTH_MOBILE)).assertEqual(288);
      expect(sparkSidebarSheetWidth(320, SIDEBAR_WIDTH_MOBILE)).assertEqual(272);
    });
    it('list_detail_wide', 0, () => {
      expect(sparkListDetailWide(0, 320, 360)).assertFalse();
      expect(sparkListDetailWide(680, 320, 360)).assertFalse();
      expect(sparkListDetailWide(681, 320, 360)).assertTrue();
    });
    it('list_pane_width', 0, () => {
      expect(sparkListPaneWidth(400, 320, false)).assertEqual(400);
      expect(sparkListPaneWidth(1000, 320, true)).assertEqual(320);
      expect(sparkListPaneWidth(600, 320, true)).assertEqual(270);
    });
    it('supporting_wide', 0, () => {
      expect(sparkSupportingWide(0, 320, 480)).assertFalse();
      expect(sparkSupportingWide(799, 320, 480)).assertFalse();
      expect(sparkSupportingWide(800, 320, 480)).assertTrue();
    });
    it('topbar_condensed', 0, () => {
      expect(sparkTopbarCondensed(0)).assertFalse();
      expect(sparkTopbarCondensed(360)).assertTrue();
      expect(sparkTopbarCondensed(520)).assertFalse();
      expect(sparkTopbarHeight(true)).assertEqual(48);
      expect(sparkTopbarHeight(false)).assertEqual(56);
    });
    it('topbar_condensed_custom_threshold', 0, () => {
      expect(sparkTopbarCondensed(600, 720)).assertTrue();
      expect(sparkTopbarCondensed(720, 720)).assertFalse();
    });
    it('sidebar_default_policy', 0, () => {
      expect(sparkSidebarDefaultPolicy(sidebarInput(0))).assertEqual('docked');
      expect(sparkSidebarDefaultPolicy(sidebarInput(615))).assertEqual('sheet');
      expect(sparkSidebarDefaultPolicy(sidebarInput(616))).assertEqual('docked');
    });
    it('sidebar_rail_policy', 0, () => {
      const p: SparkSidebarLayoutPolicy = sparkSidebarRailPolicy(480);
      expect(p(sidebarInput(0))).assertEqual('docked');
      expect(p(sidebarInput(616))).assertEqual('docked');
      expect(p(sidebarInput(528))).assertEqual('rail');
      expect(p(sidebarInput(527))).assertEqual('sheet');
      const fixed = sidebarInput(300);
      fixed.collapsible = 'none';
      expect(p(fixed)).assertEqual('docked');
    });
    it('sidebar_row_width', 0, () => {
      expect(sparkSidebarRowWidth('sheet', true, 'icon', 'sidebar', 256)).assertEqual(0);
      expect(sparkSidebarRowWidth('rail', true, 'offcanvas', 'sidebar', 256)).assertEqual(48);
      expect(sparkSidebarRowWidth('rail', true, 'icon', 'inset', 256)).assertEqual(64);
      expect(sparkSidebarRowWidth('docked', false, 'offcanvas', 'sidebar', 256)).assertEqual(0);
      expect(sparkSidebarRowWidth('docked', true, 'icon', 'sidebar', 256)).assertEqual(256);
    });
    it('split_default_policies', 0, () => {
      const ld: SparkSplitInput = { containerWidth: 681, paneWidth: 320, minOtherWidth: 360 };
      expect(sparkListDetailDefaultPolicy(ld)).assertTrue();
      ld.containerWidth = 680;
      expect(sparkListDetailDefaultPolicy(ld)).assertFalse();
      const sp: SparkSplitInput = { containerWidth: 800, paneWidth: 320, minOtherWidth: 480 };
      expect(sparkSupportingDefaultPolicy(sp)).assertTrue();
      sp.containerWidth = 0;
      expect(sparkSupportingDefaultPolicy(sp)).assertFalse();
    });
  });
}
