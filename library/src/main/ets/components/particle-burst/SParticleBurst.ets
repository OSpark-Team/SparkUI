import { FrameCallback } from '@kit.ArkUI';
import { sparkEmptyBuilder } from '../../core/Builders';
import { SparkAnim } from '../../core/SparkAnim';
import { SparkUI } from '../../core/SparkUI';
import { SparkTheme } from '../../theme/tokens/SparkTheme';
import { BurstDot, burstDots, drawBurst } from './BurstMotion';

class BurstFrame extends FrameCallback {
  private tick: (time: number) => void;

  constructor(tick: (time: number) => void) {
    super();
    this.tick = tick;
  }

  onFrame(frameTimeInNano: number): void {
    this.tick(frameTimeInNano / 1000000);
  }
}

/** A circular particle layer over custom content. Set a width and height, then change trigger to play. */
@ComponentV2
export struct SParticleBurst {
  /** Toggle a boolean or increment a counter to restart the burst. */
  @Param trigger: boolean | number = false;
  /** Number of sparks per burst, capped at 240. */
  @Param count: number = 68;
  /** Lifetime in milliseconds. Zero disables the effect. */
  @Param duration: number = 920;
  /** Spark color as a canvas color string. */
  @Param color: string = '#FFFFFF';
  /** Signed swirl multiplier. Zero sends sparks straight out. */
  @Param spin: number = 1;
  /** Radius multiplier for each spark. */
  @Param particleSize: number = 1;
  @BuilderParam content: () => void = sparkEmptyBuilder;
  @Consumer('sparkTheme') theme: SparkTheme = SparkUI.theme;
  private canvas: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  private dots: BurstDot[] = [];
  private ready: boolean = false;
  private queued: boolean = false;
  private started: number = -1;
  private frame: BurstFrame = new BurstFrame((now: number) => this.paint(now));

  private queueFrame(): void {
    if (!this.queued && this.ready) {
      this.queued = true;
      this.getUIContext().postFrameCallback(this.frame);
    }
  }

  @Monitor('trigger')
  play(): void {
    if (!this.ready) {
      return;
    }
    this.started = -1;
    this.dots = this.duration > 0 && SparkAnim.duration(this.theme, 'particle-burst', 'slow') > 0 ?
      burstDots(this.count) : [];
    this.queueFrame();
  }

  private paint(now: number): void {
    this.queued = false;
    if (!this.ready) {
      return;
    }
    if (this.started < 0) {
      this.started = now;
    }
    const time = this.dots.length && this.duration > 0 ? (now - this.started) / this.duration : 1;
    drawBurst(this.canvas, this.dots, time, this.color, this.spin, this.particleSize,
      this.canvas.width, this.canvas.height);
    if (time < 1) {
      this.queueFrame();
    } else {
      this.dots = [];
    }
  }

  aboutToDisappear(): void {
    this.ready = false;
    this.dots = [];
  }

  build() {
    Stack() {
      this.content()
      Canvas(this.canvas)
        .width('100%')
        .height('100%')
        .hitTestBehavior(HitTestMode.None)
        .onReady(() => {
          this.ready = true;
        })
    }
    .width('100%')
    .height('100%')
  }
}
