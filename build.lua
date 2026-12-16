return {
  name = 'lua-chess',
  version = '1.0',
  love = '12.0',
  icon = 'assets/pieces/gameroom/wn.png',
  identifier = 'com.lua.chess',
  ignore = {
    '.vscode', 'README.md', '.gitignore', '.luarc.json' -- github workflow
  },
  platforms = {'windows', 'macos', 'linux'}
}