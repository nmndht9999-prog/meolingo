export type ThemeChoice = string

declare module 'claude-code' {
  interface PluginState {
    'ascii-theme': { theme: ThemeChoice }
  }
}
