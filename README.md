# Fix TLS 1.2 para .NET Framework

Correção de registro para forçar o uso de TLS 1.2 em aplicações baseadas em **.NET Framework 4.x** no Windows — resolve falhas de comunicação com servidores que bloquearam TLS 1.0 e 1.1.

## O problema

O .NET Framework 4.x **não usa TLS 1.2 por padrão**, mesmo em versões atualizadas do Windows. Aplicações legadas que dependem do .NET para comunicação HTTPS/TLS falham silenciosamente ao tentar conectar a servidores modernos que rejeitam TLS 1.0/1.1 — protocolo considerado inseguro e removido por padrão nas principais plataformas.

**Sintomas típicos:**
- Aplicação não consegue autenticar ou sincronizar com servidor externo
- Erros de SSL/TLS sem mensagem clara ao usuário
- Problema ocorre mesmo com Windows e aplicação atualizados

## A causa raiz

O .NET Framework 4.x respeita a chave de registro `SchUseStrongCrypto`. Quando ausente (padrão), ele negocia o protocolo mais antigo suportado — que costuma ser TLS 1.0. A correção consiste em definir essa chave como `1`, forçando negociação em TLS 1.2+.

## Aplicar o fix

### Opção 1 — Arquivo .reg (duplo clique)

1. Baixe ou localize `ativar_tls12.reg`
2. Clique duas vezes e confirme os dois prompts do Windows
3. Reinicie a aplicação afetada

### Opção 2 — PowerShell (recomendado para GPO e scripts de onboarding)

```powershell
# Executar como Administrador
.\ativar_tls12.ps1
```

### Opção 3 — Manual via regedit

Adicione `SchUseStrongCrypto = DWORD:1` nos seguintes caminhos:

```
# Aplicações 64 bits
HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\.NETFramework\v4.0.30319

# Aplicações 32 bits rodando em Windows 64 bits (WoW64)
HKEY_LOCAL_MACHINE\SOFTWARE\Wow6432Node\Microsoft\.NETFramework\v4.0.30319
```

## Por que dois caminhos?

| Caminho | Aplica a |
|---|---|
| `SOFTWARE\Microsoft\.NETFramework` | Processos .NET 64 bits |
| `SOFTWARE\Wow6432Node\Microsoft\.NETFramework` | Processos .NET 32 bits em Windows 64 bits |

Em ambientes corporativos com mix de aplicações 32/64 bits, ambos precisam estar configurados.

## Distribuição em lote via GPO

Para aplicar em múltiplas máquinas sem interação do usuário:

**Opção A — Registry Policy (GPO):**
Computer Configuration → Preferences → Windows Settings → Registry → adicionar os dois valores.

**Opção B — Script de logon/startup:**
Distribua `ativar_tls12.ps1` como Startup Script via GPO (Computer Configuration → Windows Settings → Scripts → Startup).

## Referências

- [Microsoft Docs — Transport Layer Security best practices with .NET](https://learn.microsoft.com/en-us/dotnet/framework/network-programming/tls)
- [SchUseStrongCrypto registry setting](https://learn.microsoft.com/en-us/dotnet/framework/network-programming/tls#schusestrongcrypto)

## Contexto

Solução identificada e documentada durante investigação de falha de comunicação de sistema corporativo com servidores externos. O problema raiz era a ausência da chave `SchUseStrongCrypto` no .NET Framework, fazendo a aplicação negociar TLS 1.0 com servidores que já haviam desativado esse protocolo por questões de segurança.
