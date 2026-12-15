import { expect, test } from 'claude-code/testing'

const PANE = {
  plugin: 'ascii-theme',
  component: 'Pane',
  requestId: 'ascii-theme',
  props: { title: 'Hình nền', isFocused: false, bodyColumns: 60, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} },
} as const

test('desktop vẽ cảnh SVG và nút chọn đổi theme', async ($, on) => {
  on('store.set', () => ({ value: undefined }))
  const ui = await $.ui.mount({ ...PANE, surface: 'desktop' })
  const svg = await ui.find({ type: 'Svg' })
  expect(svg?.props.alt).toContain('Sứa phát sáng')
  await ui.press({ key: 'koi' })
  const after = await ui.find({ type: 'Svg' })
  expect(after?.props.alt).toContain('Hồ cá Koi')
  await ui.unmount()
})

test('terminal chỉ hiện bảng chọn', async ($, on) => {
  const ui = await $.ui.mount({ ...PANE, surface: 'terminal' })
  expect((await ui.find({ type: 'Text', text: /desktop/ }))?.text).toContain('desktop')
  await ui.unmount()
})
