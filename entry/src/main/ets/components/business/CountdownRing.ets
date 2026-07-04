@Component
export struct CountdownRing {
  progress: number = 0;
  remainingText: string = '00:00';
  phaseLabel: string = '专注';

  build() {
    Stack() {
      Progress({
        value: this.progress,
        total: 100,
        type: ProgressType.Ring
      })
        .width(160)
        .height(160)
        .color('#4CAF50')
        .style({ strokeWidth: 10 })

      Column() {
        Text(this.remainingText)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text(this.phaseLabel)
          .fontSize(14)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
    }
    .width(160)
    .height(160)
  }
}
