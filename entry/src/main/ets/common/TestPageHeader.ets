@Component
export struct TestPageHeader {
  title: string = '';
  onBack: () => void = () => {};

  build() {
    Row() {
      Text('<')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .padding(6)
        .onClick(() => this.onBack())

      Text(this.title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .maxLines(1)

      Text(' ').width(24)
    }
    .width('100%')
    .padding({ top: 4, bottom: 6 })
  }
}
