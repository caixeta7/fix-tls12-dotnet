# ============================================================
# Fix TLS 1.2 para .NET Framework 4.x
# ============================================================
# Força o uso de TLS 1.2 como protocolo padrão em aplicações
# baseadas em .NET Framework, via registro do Windows.
#
# Equivalente a aplicar o arquivo ativar_tls12.reg manualmente,
# mas via PowerShell (útil para GPO, scripts de onboarding, etc.)
# ============================================================

#Requires -RunAsAdministrator

Write-Host "=== FIX TLS 1.2 PARA .NET FRAMEWORK ===" -ForegroundColor Cyan
Write-Host ""

$keys = @(
    "HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319",
    "HKLM:\SOFTWARE\Wow6432Node\Microsoft\.NETFramework\v4.0.30319"
)

foreach ($key in $keys) {
    try {
        if (-not (Test-Path $key)) {
            New-Item -Path $key -Force | Out-Null
        }

        Set-ItemProperty -Path $key -Name "SchUseStrongCrypto" -Value 1 -Type DWord -Force
        Write-Host "[OK] $key" -ForegroundColor Green

    } catch {
        Write-Host "[ERRO] $key — $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "Ajuste aplicado. Reinicie as aplicações .NET para que a alteração tenha efeito." -ForegroundColor Yellow
