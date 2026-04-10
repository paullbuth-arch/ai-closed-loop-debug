@echo off
REM SSH 免密登录一键配置 (Windows)
REM 作者：Seeed

echo ================================
echo  SSH 免密登录配置 (Windows)
echo  作者：Seeed
echo ================================
echo.

set /p TARGET=请输入目标地址 (如 root@192.168.1.1):

REM 检查密钥
if not exist "%USERPROFILE%\.ssh\id_ed25519" (
    echo.
    echo 生成 SSH 密钥...
    ssh-keygen -t ed25519 -N ""
) else (
    echo SSH 密钥已存在
)

REM 推送公钥
echo.
echo 推送公钥到 %TARGET%...
ssh-copy-id %TARGET% 2>nul || (
    echo ssh-copy-id 不可用，手动推送...
    type "%USERPROFILE%\.ssh\id_ed25519.pub" | ssh %TARGET% "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"
)

REM 验证
echo.
echo 验证免密登录...
ssh -o BatchMode=yes -o ConnectTimeout=5 %TARGET% "echo OK" && (
    echo.
    echo 免密登录配置成功！
    echo AI Agent 可通过 ssh %TARGET% 'command' 闭环调试
) || (
    echo.
    echo 验证失败，请手动检查
)

echo.
pause
