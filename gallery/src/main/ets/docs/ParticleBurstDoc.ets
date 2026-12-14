import {
  SAvatar, SButton, SCard, SCardContent, SIcon, SParticleBurst, SSlider, SSwitch, SToggle, SparkAnim, SparkUI, SparkTheme
} from '@ospark/sparkui';
import { DemoBlock, DocHeader, DocSection } from '../shell/DocKit';

const LOCK_CODE = `@Local locked: boolean = false;

@LocalBuilder
lockIcon() {
  Stack() {
    SIcon({ name: 'rotate-ccw', sizing: 42, color: '#FFFFFF' })
      .rotate({ angle: this.locked ? -90 : 90 })
      .animation({ duration: 360 })
    SIcon({ name: this.locked ? 'lock' : 'lock-open', sizing: 17, color: '#FFFFFF' })
  }
}

SParticleBurst({ trigger: this.locked, spin: this.locked ? 1 : -1, content: this.lockIcon })
.width(88)
.height(88)
.borderRadius(44)
.backgroundColor(this.locked ? '#3074F4' : '#182736')
.onClick(() => { this.locked = !this.locked; })`;

const REPLAY_CODE = `@Local pulse: number = 0;

@LocalBuilder
sparkIcon() {
  SIcon({ name: 'sparkles', sizing: 32, color: '#FFE3A5' })
}

SParticleBurst({ trigger: this.pulse, color: '#FFE3A5', count: 96,
  duration: 1150, spin: -1.4, particleSize: 1.25, content: this.sparkIcon })
.width(108)
.height(108)
.backgroundColor('#24233C')
.borderRadius(54)
.onClick(() => { this.pulse++; })`;

const BUTTON_CODE = `@Local sent: number = 0;

@LocalBuilder
sendButton() {
  SButton({ icon: 'send', text: 'Send' })
    .onClick(() => { this.sent++; })
}

Column({ space: 4 }) {
  SParticleBurst({ trigger: this.sent, count: 52, duration: 620, spin: 0,
    particleSize: 1.4, color: '#4988F5', content: this.sendButton })
    .width(140)
    .height(96)
  Text(\`Sent · \${this.sent}\`).fontSize(13).fontColor(this.theme.colors.mutedForeground)
}`;

const SWITCH_CODE = `@Local notify: boolean = false;

@LocalBuilder
notificationSwitch() {
  SSwitch({ checked: this.notify!!, sizing: 'lg' })
    .accessibilityText('Notifications')
}

Row({ space: 12 }) {
  SIcon({ name: this.notify ? 'bell' : 'bell-off', sizing: 20,
    color: this.theme.colors.foreground })
  Text(this.notify ? 'Alerts on' : 'Alerts off')
    .fontSize(15)
    .fontColor(this.theme.colors.foreground)
  SParticleBurst({ trigger: this.notify, count: 42, duration: 740,
    color: this.notify ? '#14B88C' : '#8996AD', spin: this.notify ? 1 : -1,
    particleSize: 1.6, content: this.notificationSwitch })
    .width(88)
    .height(88)
}`;

const TOGGLE_CODE = `@Local saved: boolean = false;
@Local savedPulse: number = 0;

@LocalBuilder
saveToggle() {
  SToggle({ icon: 'bookmark', text: this.saved ? 'Saved' : 'Save', variant: 'outline',
    pressed: this.saved, onPressedChange: (value: boolean) => {
      this.saved = value;
      if (value) {
        this.savedPulse++;
      }
    } })
}

SParticleBurst({ trigger: this.savedPulse, color: '#DC9324', count: 86,
  duration: 960, spin: 0.45, particleSize: 1.35, content: this.saveToggle })
  .width(144)
  .height(110)`;

const AVATAR_CODE = `@Local online: boolean = false;

@LocalBuilder
presenceAvatar() {
  SAvatar({ fallback: 'OK', sizing: 60, ring: true,
    status: this.online ? 'online' : 'offline', label: 'Okysu' })
}

Column({ space: 4 }) {
  SParticleBurst({ trigger: this.online, color: this.online ? '#10B981' : '#94A3B8',
    count: 72, duration: 1040, spin: 1.8, content: this.presenceAvatar })
    .width(108)
    .height(108)
    .accessibilityText('Change presence')
    .focusable(true)
    .onClick(() => { this.online = !this.online; })
  Text(this.online ? 'Online' : 'Offline')
    .fontSize(14)
    .fontColor(this.theme.colors.mutedForeground)
}`;

const CARD_CODE = `@Local complete: boolean = false;
@Local completionPulse: number = 0;

@LocalBuilder
achievement() {
  SIcon({ name: this.complete ? 'check' : 'zap', sizing: 24,
    color: this.complete ? '#10B981' : '#D97706' })
}

SCard({ sizing: 'sm' }) {
  SCardContent() {
    Row({ space: 8 }) {
      SParticleBurst({ trigger: this.completionPulse, count: 76, duration: 1050,
        color: '#10B981', particleSize: 1.65, content: this.achievement })
        .width(68)
        .height(68)
      Column({ space: 4 }) {
        Text('Daily focus').fontSize(16).fontWeight(FontWeight.Medium)
          .fontColor(this.theme.colors.foreground)
        Text(this.complete ? 'Complete' : '25 min')
          .fontSize(13).fontColor(this.theme.colors.mutedForeground)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      SButton({ text: this.complete ? 'Reset' : 'Finish', sizing: 'sm',
        variant: this.complete ? 'outline' : 'default' })
        .onClick(() => {
          this.complete = !this.complete;
          if (this.complete) {
            this.completionPulse++;
          }
        })
    }
    .width('100%')
  }
}`;

const LAB_CODE = `@Local sample: number = 0;
@Local density: number = 88;
@Local durationMs: number = 900;
@Local swirl: number = 1;
@Local dotScale: number = 1.25;

@LocalBuilder
sampleStar() {
  SIcon({ name: 'star', sizing: 34, color: '#D9D6FF' })
}

@LocalBuilder
setting(label: string, value: number, min: number, max: number, step: number,
  update: (next: number) => void) {
  Row({ space: 8 }) {
    Text(label).fontSize(13).width(68).fontColor(this.theme.colors.foreground)
    SSlider({ value: value, min: min, max: max, step: step, label: label,
      length: 124, onValueChange: update })
    Text(value.toString()).fontSize(13).width(38).textAlign(TextAlign.End)
      .fontColor(this.theme.colors.mutedForeground)
  }
}

Column({ space: 12 }) {
  SParticleBurst({ trigger: this.sample, count: this.density, duration: this.durationMs,
    spin: this.swirl, particleSize: this.dotScale, color: '#C4B5FD', content: this.sampleStar })
    .width(132)
    .height(132)
    .borderRadius(66)
    .backgroundColor('#17142D')
    .focusable(true)
    .accessibilityText('Replay')
    .onClick(() => { this.sample++; })
  this.setting('Count', this.density, 8, 240, 8, (v: number) => { this.density = v; })
  this.setting('Time (ms)', this.durationMs, 200, 2000, 100, (v: number) => { this.durationMs = v; })
  this.setting('Spin', this.swirl, -3, 3, 0.25, (v: number) => { this.swirl = v; })
  this.setting('Size', this.dotScale, 0.5, 3, 0.25, (v: number) => { this.dotScale = v; })
  SButton({ text: 'Reset', variant: 'outline', sizing: 'sm' })
    .onClick(() => {
      this.density = 88;
      this.durationMs = 900;
      this.swirl = 1;
      this.dotScale = 1.25;
      this.sample++;
    })
}`;

@ComponentV2
export struct ParticleBurstDoc {
  @Consumer('sparkTheme') theme: SparkTheme = SparkUI.theme;
  @Local locked: boolean = false;
  @Local pulse: number = 0;
  @Local sent: number = 0;
  @Local notify: boolean = false;
  @Local saved: boolean = false;
  @Local savedPulse: number = 0;
  @Local online: boolean = false;
  @Local complete: boolean = false;
  @Local completionPulse: number = 0;
  @Local sample: number = 0;
  @Local density: number = 88;
  @Local durationMs: number = 900;
  @Local swirl: number = 1;
  @Local dotScale: number = 1.25;

  @LocalBuilder
  lockIcon() {
    Stack() {
      SIcon({ name: 'rotate-ccw', sizing: 42, strokeWidth: 1.7, color: '#FFFFFF' })
        .rotate({ angle: this.locked ? -90 : 90 })
        .animation(SparkAnim.attr(this.theme, 'particle-burst', 'slow'))
      SIcon({ name: this.locked ? 'lock' : 'lock-open', sizing: 17, color: '#FFFFFF' })
    }
  }

  @LocalBuilder
  sparkIcon() {
    SIcon({ name: 'sparkles', sizing: 32, color: '#FFE3A5' })
  }

  @LocalBuilder
  sendButton() {
    SButton({ icon: 'send', text: 'Send' })
      .onClick(() => { this.sent++; })
  }

  @LocalBuilder
  notificationSwitch() {
    SSwitch({ checked: this.notify!!, sizing: 'lg' })
      .accessibilityText('Notifications')
  }

  @LocalBuilder
  saveToggle() {
    SToggle({ icon: 'bookmark', text: this.saved ? 'Saved' : 'Save', variant: 'outline',
      pressed: this.saved, onPressedChange: (value: boolean) => {
        this.saved = value;
        if (value) {
          this.savedPulse++;
        }
      } })
  }

  @LocalBuilder
  presenceAvatar() {
    SAvatar({ fallback: 'OK', sizing: 60, ring: true,
      status: this.online ? 'online' : 'offline', label: 'Okysu' })
  }

  @LocalBuilder
  achievement() {
    SIcon({ name: this.complete ? 'check' : 'zap', sizing: 24,
      color: this.complete ? '#10B981' : '#D97706' })
  }

  @LocalBuilder
  sampleStar() {
    SIcon({ name: 'star', sizing: 34, color: '#D9D6FF' })
  }

  @LocalBuilder
  setting(label: string, value: number, min: number, max: number, step: number,
    update: (next: number) => void) {
    Row({ space: 8 }) {
      Text(label).fontSize(13).width(68).fontColor(this.theme.colors.foreground)
      SSlider({ value: value, min: min, max: max, step: step, label: label,
        length: 124, onValueChange: update })
      Text(value.toString()).fontSize(13).width(38).textAlign(TextAlign.End)
        .fontColor(this.theme.colors.mutedForeground)
    }
  }

  build() {
    Column({ space: 16 }) {
      DocHeader({
        title: 'Particle Burst',
        lead: 'Tap the lock to release a ring of sparks. The particles stay inside the circle and fade at the edge.'
      })
      DocSection({ title: 'Icon · rotation lock' })
      DemoBlock({ code: LOCK_CODE }) {
        Column({ space: 12 }) {
          SParticleBurst({ trigger: this.locked, spin: this.locked ? 1 : -1, content: this.lockIcon })
          .width(88)
          .height(88)
          .borderRadius(44)
          .backgroundColor(this.locked ? '#3074F4' : '#182736')
          .animation(SparkAnim.attr(this.theme, 'particle-burst', 'normal'))
          .accessibilityText('Rotation lock')
          .accessibilityChecked(this.locked)
          .accessibilityRole(AccessibilityRoleType.TOGGLER)
          .focusable(true)
          .onClick(() => { this.locked = !this.locked; })
          Text(this.locked ? 'Rotation locked' : 'Rotation unlocked')
            .fontSize(14)
            .fontColor(this.theme.colors.mutedForeground)
        }
      }
      DocSection({
        title: 'Replay on every tap',
        description: 'Increment a counter for repeated bursts. Adjust count, color, duration, particleSize and spin independently.'
      })
      DemoBlock({ code: REPLAY_CODE }) {
        SParticleBurst({ trigger: this.pulse, color: '#FFE3A5', count: 96,
          duration: 1150, spin: -1.4, particleSize: 1.25, content: this.sparkIcon })
        .width(108)
        .height(108)
        .backgroundColor('#24233C')
        .borderRadius(54)
        .accessibilityText('Replay sparks')
        .focusable(true)
        .onClick(() => { this.pulse++; })
      }
      DocSection({
        title: 'Button · repeatable action',
        description: 'Tap Send repeatedly. Each click restarts the burst without disabling the button.'
      })
      DemoBlock({ code: BUTTON_CODE }) {
        Column({ space: 4 }) {
          SParticleBurst({ trigger: this.sent, count: 52, duration: 620, spin: 0,
            particleSize: 1.4, color: '#4988F5', content: this.sendButton })
            .width(140)
            .height(96)
          Text(`Sent · ${this.sent}`).fontSize(13).fontColor(this.theme.colors.mutedForeground)
        }
      }
      DocSection({
        title: 'Switch · both directions',
        description: 'Turn notifications on or off. The switch owns the gesture and the particle layer follows its value.'
      })
      DemoBlock({ code: SWITCH_CODE }) {
        Row({ space: 12 }) {
          SIcon({ name: this.notify ? 'bell' : 'bell-off', sizing: 20,
            color: this.theme.colors.foreground })
          Text(this.notify ? 'Alerts on' : 'Alerts off')
            .fontSize(15)
            .fontColor(this.theme.colors.foreground)
          SParticleBurst({ trigger: this.notify, count: 42, duration: 740,
            color: this.notify ? '#14B88C' : '#8996AD', spin: this.notify ? 1 : -1,
            particleSize: 1.6, content: this.notificationSwitch })
            .width(88)
            .height(88)
        }
      }
      DocSection({
        title: 'Toggle · only when selected',
        description: 'Save the item to play the effect. Removing it stays quiet.'
      })
      DemoBlock({ code: TOGGLE_CODE }) {
        SParticleBurst({ trigger: this.savedPulse, color: '#DC9324', count: 86,
          duration: 960, spin: 0.45, particleSize: 1.35, content: this.saveToggle })
          .width(144)
          .height(110)
      }
      DocSection({
        title: 'Avatar · presence',
        description: 'Tap the avatar to change presence. A larger particle layer leaves space around the status dot.'
      })
      DemoBlock({ code: AVATAR_CODE }) {
        Column({ space: 4 }) {
          SParticleBurst({ trigger: this.online, color: this.online ? '#10B981' : '#94A3B8',
            count: 72, duration: 1040, spin: 1.8, content: this.presenceAvatar })
            .width(108)
            .height(108)
            .accessibilityText('Change presence')
            .focusable(true)
            .onClick(() => { this.online = !this.online; })
          Text(this.online ? 'Online' : 'Offline')
            .fontSize(14)
            .fontColor(this.theme.colors.mutedForeground)
        }
      }
      DocSection({
        title: 'Card · completion',
        description: 'Finish the session to celebrate inside the card. Reset it to try again.'
      })
      DemoBlock({ code: CARD_CODE, centered: false }) {
        SCard({ sizing: 'sm' }) {
          SCardContent() {
            Row({ space: 8 }) {
              SParticleBurst({ trigger: this.completionPulse, count: 76, duration: 1050,
                color: '#10B981', particleSize: 1.65, content: this.achievement })
                .width(68)
                .height(68)
              Column({ space: 4 }) {
                Text('Daily focus').fontSize(16).fontWeight(FontWeight.Medium)
                  .fontColor(this.theme.colors.foreground)
                Text(this.complete ? 'Complete' : '25 min')
                  .fontSize(13).fontColor(this.theme.colors.mutedForeground)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              SButton({ text: this.complete ? 'Reset' : 'Finish', sizing: 'sm',
                variant: this.complete ? 'outline' : 'default' })
                .onClick(() => {
                  this.complete = !this.complete;
                  if (this.complete) {
                    this.completionPulse++;
                  }
                })
            }
            .width('100%')
          }
        }
      }
      DocSection({
        title: 'Tune the burst',
        description: 'Adjust the controls, then tap the star to replay. Set spin to zero for straight rays.'
      })
      DemoBlock({ code: LAB_CODE }) {
        Column({ space: 12 }) {
          SParticleBurst({ trigger: this.sample, count: this.density, duration: this.durationMs,
            spin: this.swirl, particleSize: this.dotScale, color: '#C4B5FD', content: this.sampleStar })
            .width(132)
            .height(132)
            .borderRadius(66)
            .backgroundColor('#17142D')
            .focusable(true)
            .accessibilityText('Replay')
            .onClick(() => { this.sample++; })
          this.setting('Count', this.density, 8, 240, 8, (v: number) => { this.density = v; })
          this.setting('Time (ms)', this.durationMs, 200, 2000, 100, (v: number) => { this.durationMs = v; })
          this.setting('Spin', this.swirl, -3, 3, 0.25, (v: number) => { this.swirl = v; })
          this.setting('Size', this.dotScale, 0.5, 3, 0.25, (v: number) => { this.dotScale = v; })
          SButton({ text: 'Reset', variant: 'outline', sizing: 'sm' })
            .onClick(() => {
              this.density = 88;
              this.durationMs = 900;
              this.swirl = 1;
              this.dotScale = 1.25;
              this.sample++;
            })
        }
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
