import { CardBoardItem, CardBoardSize, SCardBoard, SButton, SIcon, SparkTheme, SparkUI } from '@ospark/sparkui';
import { DemoBlock, DocHeader } from '../shell/DocKit';

class Reading implements CardBoardItem {
  id: string;
  title: string;
  value: string;
  hint: string;
  full: boolean;
  heightScale: number;

  constructor(id: string, title: string, value: string, hint: string, full: boolean = false, heightScale: number = 1) {
    this.id = id;
    this.title = title;
    this.value = value;
    this.hint = hint;
    this.full = full;
    this.heightScale = heightScale;
  }
}

const readings: Reading[] = [
  new Reading('hourly', 'Hourly forecast', '', '', true),
  new Reading('wind', 'Wind', '8 km/h', 'Northwest · Gusts to 14 km/h'),
  new Reading('humidity', 'Humidity', '63%', 'Dew point −22°'),
  new Reading('sun', 'Sunrise & sunset', '07:07    —    15:49', '8 hours 42 minutes of daylight', true),
  new Reading('visibility', 'Visibility', '7 km', 'Light morning haze'),
  new Reading('pressure', 'Pressure', '1041 hPa', 'Steady'),
  new Reading('air', 'Air quality', '78 AQI', 'Moderate · Main pollutant PM₂.₅', true),
  new Reading('uv', 'UV index', '0', 'Low'),
  new Reading('feels', 'Feels like', '−20°', 'Wind chill'),
  new Reading('snow', 'Snowfall', '2 cm', 'Expected over the next 24 hours', true),
  new Reading('moon', 'Moonrise', '10:12', 'Moonset at 20:33'),
  new Reading('cloud', 'Cloud cover', '24%', 'Mostly clear'),
  new Reading('rain', 'Precipitation', '10%', 'Chance in the next hour')
];

const sizes: CardBoardSize[] = [
  { full: false, heightScale: 1 }, { full: false, heightScale: 1.6 },
  { full: true, heightScale: 1 }, { full: true, heightScale: 1.6 }
];

const initialCount = 10;

const CODE = `import { CardBoardItem, CardBoardSize, SCardBoard } from '@ospark/sparkui';

@ComponentV2
struct MyBoard {
  private catalog: CardBoardItem[] = [
    { id: 'wind', title: 'Wind' }, { id: 'air', title: 'Air quality' },
    { id: 'sun', title: 'Sunrise', full: true }
  ];
  @Local cards: CardBoardItem[] = this.catalog.slice(0, 2);

  @Builder
  reading(item: CardBoardItem) {
    Text(item.id === 'wind' ? '8 km/h' : item.id === 'air' ? '78 AQI' : '07:07')
      .fontSize(24)
  }

  build() {
    SCardBoard({
      items: this.cards, body: this.reading, catalog: this.catalog,
      swipeToDismiss: true,
      sizePresets: [
        { full: false, heightScale: 1 }, { full: true, heightScale: 1 },
        { full: false, heightScale: 1.6 }, { full: true, heightScale: 1.6 }
      ],
      onResize: (item: CardBoardItem, size: CardBoardSize) => {
        const next: CardBoardItem = {
          id: item.id, title: item.title, full: size.full, heightScale: size.heightScale
        };
        this.cards = this.cards.map((c: CardBoardItem) => c.id === item.id ? next : c);
      },
      onChange: (next: CardBoardItem[]) => { this.cards = next; }
    }).height(380)
  }
}`;

@ComponentV2
export struct CardBoardDoc {
  @Local cards: CardBoardItem[] = readings.slice(0, initialCount);
  @Local editing: boolean = false;
  @Consumer('sparkTheme') theme: SparkTheme = SparkUI.theme;

  private resize(item: CardBoardItem, size: CardBoardSize): void {
    const reading = item as Reading;
    this.cards = this.cards.map((card: CardBoardItem) => card.id === reading.id ?
      new Reading(reading.id, reading.title, reading.value, reading.hint, size.full, size.heightScale) : card);
  }

  @Builder
  reading(item: CardBoardItem) {
    if (item.id === 'hourly') {
      Row() {
        ForEach(['Now', '10 AM', '11 AM', 'Noon', '1 PM'], (time: string, index: number) => {
          Column() {
            Text(['−17°', '−16°', '−15°', '−16°', '−16°'][index])
              .minFontSize(11)
              .maxFontSize(23)
              .maxLines(1)
              .fontColor(this.theme.colors.cardForeground)
            SIcon({ name: index === 2 || index === 3 ? 'cloud' : 'sun', sizing: 22,
              color: this.theme.colors.foreground })
            Text(time).fontSize(13).fontColor(this.theme.colors.mutedForeground)
          }
          .height('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.SpaceBetween)
        })
      }.width('100%')
    } else {
      Text((item as Reading).value)
        .maxLines(1)
        .minFontSize(15)
        .maxFontSize(30)
        .fontColor(this.theme.colors.cardForeground)
      Blank()
      Text((item as Reading).hint)
        .fontSize(13)
        .fontColor(this.theme.colors.mutedForeground)
    }
  }

  build() {
    Column({ space: 16 }) {
      DocHeader({
        title: 'Card Board',
        lead: 'Hold any card to edit. Drag a border to resize or the center to move. Swipe to dismiss outside edit mode.'
      })
      DemoBlock({ code: CODE, centered: false }) {
        Column({ space: 12 }) {
          Row({ space: 8 }) {
            Text('Harbin   −17°')
              .fontSize(20)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.theme.colors.foreground)
            Blank()
            SButton({ text: this.editing ? 'Done' : 'Edit', sizing: 'sm' })
              .onClick(() => { this.editing = !this.editing; })
            SButton({ text: 'Reset', variant: 'outline', sizing: 'sm' })
              .onClick(() => {
                this.cards = readings.slice(0, initialCount);
                this.editing = false;
              })
          }
          .width('100%')
          SCardBoard({
            items: this.cards, body: this.reading, swipeToDismiss: true,
            editing: this.editing!!, catalog: readings, sizePresets: sizes,
            onResize: (item: CardBoardItem, size: CardBoardSize) => this.resize(item, size),
            onChange: (next: CardBoardItem[]) => { this.cards = next; }
          }).height(380)
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.theme.colors.muted)
        .borderRadius(24)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
