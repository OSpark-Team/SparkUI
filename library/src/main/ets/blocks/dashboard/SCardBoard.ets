import { SparkUI } from '../../core/SparkUI';
import { SIcon } from '../../icons/SIcon';
import { SButton } from '../../components/button/SButton';
import { SparkTheme } from '../../theme/tokens/SparkTheme';
import { BoardEdges, boardEdges, boardDismiss, boardMagnet, boardSnap, CardBoardSize, boardMove, boardSlots, boardTarget, boardVisibleHeight, CardBoardItem, CardSlot } from './CardBoardLayout';

@Builder
function emptyBody(item: CardBoardItem) {
}

/** Controlled two-column board. Give it a bounded viewport and apply onChange to items. */
@ComponentV2
export struct SCardBoard {
  /** Cards in display order. Each id must be stable, non-empty and unique. */
  @Require @Param items: CardBoardItem[] = [];
  /** Base card height in vp. Each card scales it by heightScale. */
  @Param cardHeight: number = 156;
  /** Horizontal and vertical gap between cards in vp. */
  @Param gap: number = 12;
  /** Allow horizontal dismissal outside edit mode. */
  @Param swipeToDismiss: boolean = false;
  /** Bind with !! to control the whole board. Omit for internal edit state and a Done action. */
  @Param editing: boolean | undefined = undefined;
  @Event $editing: (value: boolean) => void = () => {};
  /** Edit stroke color. A transparent 3 vp border reserves the same space while browsing. */
  @Param editBorderColor: ResourceColor = '#5682D9';
  @Local internalEditing: boolean = false;
  private readonly stroke: number = 3;
  private edges: BoardEdges = { x: 0, y: 0 };
  private downX: number = 0;
  private downY: number = 0;

  @Computed
  get isEditing(): boolean {
    return this.editing ?? this.internalEditing;
  }
  /** Available cards. Editing offers only ids missing from items. */
  @Param catalog: CardBoardItem[] = [];
  /** Snap targets. full selects full or half width and heightScale multiplies cardHeight. */
  @Param sizePresets: CardBoardSize[] = [{ full: false, heightScale: 1 }, { full: true, heightScale: 1 }];
  /** Enables edge resizing. Apply the selected preset to the matching item on release. */
  @Event onResize: ((item: CardBoardItem, size: CardBoardSize) => void) | undefined = undefined;
  /** Replace items with the returned array after adding, removing or reordering cards. */
  @Event onChange: (items: CardBoardItem[]) => void = () => {};
  @BuilderParam body: (item: CardBoardItem) => void = emptyBody;
  @Consumer('sparkTheme') theme: SparkTheme = SparkUI.theme;
  private scroller: Scroller = new Scroller();
  private readonly header: number = 36;
  @Local boardWidth: number = 0;
  @Local scrollY: number = 0;
  @Local dragging: number = -1;
  @Local resizing: boolean = false;
  @Local snap: number = -1;
  @Local target: number = -1;
  @Local swiping: number = -1;
  @Local dx: number = 0;
  @Local dy: number = 0;
  @Local leaving: boolean = false;

  @Computed
  get available(): CardBoardItem[] {
    return this.catalog.filter((candidate: CardBoardItem) => this.index(candidate.id) < 0);
  }

  @Computed
  get slots(): CardSlot[] {
    return boardSlots(this.items, this.boardWidth, this.cardHeight, this.gap);
  }

  @Computed
  get preview(): CardSlot[] {
    if (this.resizing && this.snap >= 0) {
      const next = this.items.slice();
      const size = this.sizePresets[this.snap];
      const item = next[this.dragging];
      next[this.dragging] = { id: item.id, title: item.title, full: size.full, heightScale: size.heightScale };
      return boardSlots(next, this.boardWidth, this.cardHeight, this.gap);
    }
    if (this.dragging < 0 || this.target === this.dragging) {
      return this.slots;
    }
    const slots = boardSlots(boardMove(this.items, this.dragging, this.target),
      this.boardWidth, this.cardHeight, this.gap);
    // Map preview positions back to the stable input order.
    slots.splice(this.dragging, 0, slots.splice(this.target, 1)[0]);
    return slots;
  }

  @Computed
  get contentHeight(): number {
    return this.slots.reduce((bottom: number, slot: CardSlot) => Math.max(bottom, slot.y + slot.height), 0);
  }

  private index(id: string): number {
    return this.items.findIndex((item: CardBoardItem) => item.id === id);
  }

  private slot(id: string): CardSlot {
    const i = this.index(id);
    if (this.resizing && i === this.dragging) {
      const start = this.slots[i];
      const target = this.preview[i];
      const w = boardMagnet(Math.max(80, Math.min(this.boardWidth,
        start.width + this.dx)), target.width);
      const h = boardMagnet(Math.max(64, start.height + this.dy), target.height);
      return {
        x: this.edges.x < 0 ? start.x + start.width - w : start.x,
        y: this.edges.y < 0 ? start.y + start.height - h : start.y,
        width: w, height: h
      };
    }
    return (i === this.dragging ? this.slots[i] : this.preview[i]) ?? { x: 0, y: 0, width: 0, height: 0 };
  }

  private heightFor(id: string): number {
    const slot = this.slot(id);
    return this.index(id) === this.dragging ? slot.height : boardVisibleHeight(slot.y - this.scrollY, slot.height);
  }

  @Monitor('items', 'boardWidth', 'sizePresets')
  reset(): void {
    this.resizing = false;
    this.snap = -1;
    this.dragging = -1;
    this.target = -1;
    this.swiping = -1;
    this.dx = 0;
    this.dy = 0;
    this.leaving = false;
  }

  @Monitor('editing')
  endEditing(): void {
    if (!this.isEditing) {
      this.reset();
    }
  }

  private lift(id: string): void {
    if (this.leaving || this.heightFor(id) < this.header) {
      return;
    }
    this.dragging = this.index(id);
    this.target = this.dragging;
    const slot = this.slots[this.dragging];
    this.edges = boardEdges(this.downX, this.downY, slot.width, slot.height);
    if (this.onResize && this.sizePresets.length && (this.edges.x !== 0 || this.edges.y !== 0)) {
      this.resizing = true;
      this.snap = this.nearest(slot.width, slot.height);
    }
  }

  private nearest(width: number, height: number): number {
    return boardSnap(this.sizePresets, this.snap, width, height,
      (this.boardWidth - this.gap) / 2, this.boardWidth, this.cardHeight);
  }

  private move(event: GestureEvent): void {
    if (this.dragging < 0) {
      return;
    }
    this.dx = event.offsetX * (this.resizing ? this.edges.x : 1);
    this.dy = event.offsetY * (this.resizing ? this.edges.y : 1);
    const start = this.slots[this.dragging];
    if (this.resizing) {
      const preset = this.nearest(start.width + this.dx, start.height + this.dy);
      if (preset !== this.snap) {
        this.getUIContext().animateTo({ duration: 145, curve: Curve.EaseOut }, () => {
          this.snap = preset;
        });
      }
      return;
    }
    const hit = boardTarget(this.slots, start.x + start.width / 2 + this.dx,
      start.y + start.height / 2 + this.dy, this.items[this.dragging].full ? this.dragging : -1);
    if (hit >= 0 && hit !== this.target) {
      this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
        this.target = hit;
      });
    }
  }

  private drop(cancel: boolean): void {
    const from = this.dragging;
    const to = this.target;
    const size = this.resizing ? this.sizePresets[this.snap] : undefined;
    if (from < 0) {
      return;
    }
    this.getUIContext().animateTo({ duration: 220, curve: Curve.EaseOut }, () => {
      const moved = Math.abs(this.dx) + Math.abs(this.dy) > 3;
      this.reset();
      if (!cancel && size && moved) {
        this.onResize?.(this.items[from], size);
      } else if (!cancel && from !== to) {
        this.onChange(boardMove(this.items, from, to));
      }
    });
  }

  private finishSwipe(id: string, velocity: number, cancel: boolean): void {
    if (this.swiping !== this.index(id) || this.leaving) {
      return;
    }
    if (cancel || !boardDismiss(this.dx, velocity, this.slot(id).width)) {
      this.getUIContext().animateTo({ duration: 180 }, () => this.reset());
      return;
    }
    this.leaving = true;
    this.getUIContext().animateTo({
      duration: 170,
      curve: Curve.EaseIn,
      onFinish: () => {
        if (this.leaving && this.swiping === this.index(id)) {
          this.getUIContext().animateTo({ duration: 210 }, () => {
            this.reset();
            this.onChange(this.items.filter((item: CardBoardItem) => item.id !== id));
          });
        }
      }
    }, () => {
      this.dx = this.dx > 0 ? this.boardWidth : -this.boardWidth;
    });
  }

  @Builder
  editButton(icon: string, label: string, action: () => void) {
    Button({ type: ButtonType.Circle }) {
      SIcon({ name: icon, sizing: 16, color: this.theme.colors.foreground })
    }
    .width(32)
    .height(32)
    .backgroundColor(this.theme.colors.muted)
    .accessibilityText(label)
    .onClick(() => {
      this.getUIContext().animateTo({ duration: 210, curve: Curve.EaseOut }, action);
    })
  }

  @Builder
  tile(item: CardBoardItem) {
    Column() {
      Row({ space: 4 }) {
        Text(item.title)
          .fontSize(14)
          .fontColor(this.theme.colors.mutedForeground)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        if (this.isEditing) {
          this.editButton('minus', 'Remove', () => {
            this.onChange(this.items.filter((other: CardBoardItem) => other.id !== item.id));
          })
        }
      }
      .height(this.header)
      .width('100%')
      .padding({ left: 14, right: 8 })
      Stack({ alignContent: Alignment.BottomStart }) {
        Column() {
          this.body(item)
        }
        .width('100%')
        .height(this.slot(item.id).height - this.header - 2 * this.stroke)
        .padding({ left: 14, right: 14, bottom: 14 })
        .alignItems(HorizontalAlign.Start)
        .translate({ y: this.heightFor(item.id) - this.slot(item.id).height })
      }
      .width('100%')
      .height(this.slot(item.id).height - this.header - 2 * this.stroke)
      .clip(true)
      .opacity(Math.min(1, Math.max(0, (this.heightFor(item.id) - this.header) / 32)))
    }
    .width(this.slot(item.id).width)
    .height(this.heightFor(item.id))
    .backgroundColor(this.theme.colors.card)
    .border({ width: this.stroke, radius: 18, color: this.isEditing ? this.editBorderColor : Color.Transparent })
    .clip(true)
    .opacity(this.swiping === this.index(item.id) ? Math.max(0, 1 - Math.abs(this.dx) /
      Math.max(1, this.slot(item.id).width)) : this.dragging === this.index(item.id) ? 0.87 :
      Math.min(1, this.heightFor(item.id) / this.header))
    .position({
      x: this.slot(item.id).x + (this.index(item.id) === this.dragging && !this.resizing || this.index(item.id) === this.swiping ? this.dx : 0),
      y: this.index(item.id) === this.dragging ? this.slot(item.id).y + (this.resizing ? 0 : this.dy) : Math.max(this.slot(item.id).y, this.scrollY)
    })
    .zIndex(this.index(item.id) === this.dragging || this.index(item.id) === this.swiping ? 2 : 0)
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down && event.touches.length === 1) {
        this.downX = event.touches[0].x;
        this.downY = event.touches[0].y;
      }
    })
    .gesture(
      GestureGroup(GestureMode.Exclusive,
        GestureGroup(GestureMode.Sequence,
          LongPressGesture({ duration: 350 }).onAction(() => {
            if (!this.isEditing) {
              this.internalEditing = true;
              this.$editing(true);
            }
            this.lift(item.id);
          }),
          PanGesture({ distance: 1 })
            .onActionUpdate((event: GestureEvent) => this.move(event))
            .onActionEnd(() => this.drop(false))
        ).onCancel(() => this.drop(true)),
        PanGesture({ direction: this.isEditing ? PanDirection.All :
          this.swipeToDismiss ? PanDirection.Horizontal : PanDirection.None })
          .onActionStart(() => {
            if (!this.leaving && this.dragging < 0) {
              if (this.isEditing) {
                this.lift(item.id);
              } else {
                this.swiping = this.index(item.id);
              }
            }
          })
          .onActionUpdate((event: GestureEvent) => {
            if (this.dragging === this.index(item.id)) {
              this.move(event);
            } else if (!this.leaving && this.swiping === this.index(item.id)) {
              this.dx = event.offsetX;
            }
          })
          .onActionEnd((event: GestureEvent) => {
            if (this.dragging >= 0) {
              this.drop(false);
            } else {
              this.finishSwipe(item.id, event.velocityX, false);
            }
          })
          .onActionCancel(() => {
            this.drop(true);
            this.finishSwipe(item.id, 0, true);
          })
      )
    )
  }

  @Builder
  viewport() {
    Scroll(this.scroller) {
      Stack({ alignContent: Alignment.TopStart }) {
        if (this.dragging >= 0) {
          Row()
            .width(this.preview[this.dragging].width)
            .height(this.preview[this.dragging].height)
            .position({ x: this.preview[this.dragging].x, y: this.preview[this.dragging].y })
            .border({ width: 1, color: this.theme.colors.mutedForeground, radius: 18 })
            .backgroundColor(this.theme.colors.muted)
            .hitTestBehavior(HitTestMode.None)
        }
        ForEach(this.items, (item: CardBoardItem) => {
          this.tile(item)
        }, (item: CardBoardItem) => item.id)
      }
      .width('100%')
      .height(this.contentHeight)
    }
    .width('100%')
    .layoutWeight(1)
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
    .enableScrollInteraction(this.dragging < 0 && this.swiping < 0)
    .onAreaChange((_: Area, area: Area) => {
      this.boardWidth = Number(area.width);
    })
    .onDidScroll(() => {
      this.scrollY = this.scroller.currentOffset().yOffset;
    })
  }

  build() {
    Column() {
      this.viewport()
      if (this.isEditing && (this.available.length > 0 || this.editing === undefined)) {
        Scroll() {
          Row({ space: 8 }) {
            if (this.editing === undefined) {
              SButton({ text: 'Done', sizing: 'sm' }).onClick(() => {
                this.internalEditing = false;
                this.$editing(false);
                this.reset();
              })
            }
            ForEach(this.available, (candidate: CardBoardItem) => {
              SButton({ text: candidate.title, sizing: 'sm', variant: 'outline', icon: 'plus' })
                .onClick(() => {
                  this.scroller.scrollEdge(Edge.Top);
                  this.onChange([candidate, ...this.items]);
                })
            }, (candidate: CardBoardItem) => candidate.id)
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .align(Alignment.Start)
        .width('100%')
        .margin({ top: 10 })
      }
    }
    .width('100%')
    .height('100%')
  }
}
