$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    # Generated files stay in a temporary directory, not the lab folder.
    $build = Join-Path $env:TEMP ('Seed-Lab-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $build | Out-Null
    Copy-Item -LiteralPath seed.l, seed.y -Destination $build
    Push-Location $build
    try {
        win_bison -d seed.y
        if ($LASTEXITCODE) { throw 'Bison failed' }
        win_flex seed.l
        if ($LASTEXITCODE) { throw 'Flex failed' }
        gcc seed.tab.c lex.yy.c -o seed.exe
        if ($LASTEXITCODE) { throw 'GCC failed' }
    } finally { Pop-Location }
    & (Join-Path $build 'seed.exe')
    if ($LASTEXITCODE) { throw 'Input error: see output.txt' }
    Get-Content -LiteralPath output.txt
} finally { Pop-Location }
