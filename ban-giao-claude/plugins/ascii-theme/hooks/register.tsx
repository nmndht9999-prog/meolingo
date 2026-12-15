import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import { THEMES, sceneSvg } from './scenes'
import type { ThemeId } from './scenes'

const PANE = 'ascii-theme'
const TITLE = 'Hình nền'
const theme = atom({ plugin: 'ascii-theme', key: 'theme' } as const, 'jelly')

const isTheme = (v: unknown): v is ThemeId => typeof v === 'string' && THEMES.some(t => t.id === v)

const cache = new Map<ThemeId, string>()
function svgOf(id: ThemeId) {
  let s = cache.get(id)
  if (!s) {
    s = sceneSvg(id)
    cache.set(id, s)
  }
  return s
}

async function runTheme($: EngineInterface, args: string) {
  const arg = args.trim().toLowerCase()
  if (arg === 'off' || arg === 'tat' || arg === 'tắt') {
    await $.store.set('theme', 'off')
    await $.ui.close({ id: PANE })

    return { text: 'Đã tắt hình nền.' }
  }
  const pick = THEMES.find(t => t.id === arg || t.name.toLowerCase() === arg)
  if (pick) {
    await update($, theme, () => pick.id)
    await $.store.set('theme', pick.id)
  }
  await $.ui.open({ id: PANE, title: TITLE })

  return { text: pick ? `Hình nền: ${pick.name}.` : 'Đã mở bảng chọn hình nền.' }
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({
      name: 'wallpaper',
      description: 'Chọn hình nền ASCII động: sứa, koi, rùa biển, mây, thuyền giấy, đom đóm, đêm trăng, lá thu',
      argumentHint: '[jelly|koi|honu|cloud|boat|firefly|moon|leaf|off]',
    })
    const saved = await $.store.get('theme')
    if (isTheme(saved)) {
      await update($, theme, () => saved)
      void $.ui.open({ id: PANE, title: TITLE })
    }

    return next(e)
  })

  on('command.run', { command: 'wallpaper' }, async ($, e) => {
    try {
      return await runTheme($, e.args)
    } catch (err) {
      return { text: `Không đổi được hình nền: ${err instanceof Error ? err.message : String(err)}` }
    }
  })

  on('ui.render', { component: 'Pane', requestId: PANE }, async ($, e) => {
    const current = await read($, theme)
    const id: ThemeId = isTheme(current) ? current : 'jelly'
    const name = THEMES.find(t => t.id === id)?.name ?? id
    const choose = async (next: ThemeId) => {
      await update($, theme, () => next)
      await $.store.set('theme', next)
    }

    if (e.surface === 'terminal') {
      const { Box, Button, Text } = $.ui.resolve(e)

      return (
        <Box flexDirection="column">
          <Text dimColor>Cảnh động chỉ hiện trong app Claude (desktop). Đang chọn: {name}</Text>
          <Box flexWrap="wrap">
            {THEMES.map(t => (
              <Button key={t.id} label={t.name} onPress={() => choose(t.id)} />
            ))}
          </Box>
        </Box>
      )
    }

    const { Box, Button, Svg } = $.ui.resolve(e)

    return (
      <Box flexDirection="column">
        <Box flexWrap="wrap">
          {THEMES.map(t => (
            <Button key={t.id} label={t.id === id ? `● ${t.name}` : t.name} onPress={() => choose(t.id)} />
          ))}
        </Box>
        <Svg source={svgOf(id)} alt={`Hình nền ASCII động: ${name}`} isInteractive />
      </Box>
    )
  })
}
