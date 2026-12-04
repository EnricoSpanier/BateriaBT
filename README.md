# Bateria BT

Mostra na barra de tarefas do Windows a bateria dos seus periféricos: dispositivos Bluetooth, Logitech
(pelo receptor ou pelo G HUB) e headsets, mouses, teclados e controles de outras marcas (Razer,
SteelSeries, HyperX, Corsair, ASUS ROG, Sony, PlayStation, Xbox, Pulsar, VGN e outras) direto por HID.

## Instalar pelo instalador (sem Python)

1. Baixe o **`BateriaBT-Setup.exe`** da [última versão](https://github.com/EnricoSpanier/BateriaBT/releases/latest).
2. Abra o arquivo e siga as telas. Marque **"Iniciar com o Windows"** se quiser que o app abra sozinho.

O instalador não é assinado: se aparecer "O Windows protegeu o computador", clique em **Mais informações →
Executar assim mesmo**. Com o Controle Inteligente de Aplicativos ligado, o Windows bloqueia o instalador;
nesse caso use a instalação pelo Python abaixo.

Para desinstalar: **Configurações → Aplicativos → Bateria BT → Desinstalar**.

## Requisitos (instalação pelo Python)

- Windows 10 ou 11.
- Python 3.12 ou mais novo.

## Instalação pelo Python

1. **Instale o Python.** Baixe em <https://www.python.org/downloads/windows/> e, na primeira tela do
   instalador, marque **"Add python.exe to PATH"**. Para conferir, abra o PowerShell e rode:

   ```powershell
   python --version
   ```

2. **Baixe o Bateria BT.** Com o Git:

   ```powershell
   git clone https://github.com/EnricoSpanier/BateriaBT.git
   cd BateriaBT
   ```

   Sem o Git: na página do repositório, clique em **Code → Download ZIP**, extraia a pasta e abra o
   PowerShell dentro dela.

3. **Instale as dependências:**

   ```powershell
   python -m pip install -r requirements.txt
   ```

4. **Abra o app:**

   ```powershell
   pythonw bateria_bt.py
   ```

   O `pythonw` roda sem janela de console. O app aparece na barra de tarefas e na área de notificação.

5. **(Opcional) Iniciar com o Windows.** Abra o painel (clique no app na barra de tarefas ou, no ícone da
   área de notificação, em **Abrir painel**) e ligue **"Iniciar com o Windows"**. Isso cria um atalho na
   pasta Inicializar do seu usuário apontando para a pasta onde o app está; se mover a pasta, desligue e
   ligue a opção de novo.

## Gerar o instalador (opcional)

Para levar o app a um PC sem Python, gere o `BateriaBT-Setup.exe`:

```powershell
python -m pip install pyinstaller
winget install JRSoftware.InnoSetup
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

O resultado fica em `dist\`:

- `BateriaBT-Setup.exe`: instala só para o seu usuário (sem pedir administrador) em
  `%LOCALAPPDATA%\Programs\BateriaBT`, cria o atalho no Menu Iniciar, oferece "Iniciar com o Windows" e
  aparece em "Adicionar ou remover programas". As configurações em `%APPDATA%\BateriaBT` ficam ao
  desinstalar.
- `BateriaBT\`: a pasta com o `BateriaBT.exe`, para usar sem instalar. Sem o Inno Setup, o `build.ps1`
  gera só essa pasta.

Para testar o instalador gerado (instala, confere, desinstala e reabre o app pelo Python se ele estava aberto):

```powershell
powershell -ExecutionPolicy Bypass -File .\test-installer.ps1
```

O instalador e o .exe não são assinados: o Windows pode mostrar o aviso do SmartScreen ("Mais informações
→ Executar assim mesmo"), e com o Controle Inteligente de Aplicativos ligado eles são bloqueados.

## Atualizar

No painel, em **Geral → Sistema**, clique em **Buscar atualização** e depois em **Atualizar para X**:

- **App instalado:** baixa o instalador novo, confere o arquivo, instala por cima e reabre o app.
- **Pelo Python (clone do git):** faz `git pull`, instala as dependências e reinicia o app. Se você tiver
  alterações locais que conflitem, nada muda e o erro aparece no painel.

À mão, pelo Python:

```powershell
git pull
python -m pip install -r requirements.txt
```

Depois feche o app (área de notificação → **Sair**) e abra de novo.

## Problemas comuns

- **Nada aparece:** confira se o dispositivo está ligado e pareado/conectado. Os mouses e fones dormindo
  não respondem: o app mantém a última porcentagem até eles acordarem.
- **Headsets Astro A50 Gen 5 / A50 X e G522:** com o G HUB aberto, a bateria vem do G HUB; sem ele, o app
  lê direto do fone.
- **Erros:** ficam em `%APPDATA%\BateriaBT\erros.log`. As configurações ficam em
  `%APPDATA%\BateriaBT\config.json`.

## Desinstalar

1. No painel, desligue **"Iniciar com o Windows"** e feche o app (**Sair**).
2. Apague a pasta do Bateria BT e, se quiser, `%APPDATA%\BateriaBT`.

## Licença

[Mozilla Public License 2.0](LICENSE). Pode usar, alterar e distribuir, inclusive junto com código
fechado; quem alterar e distribuir arquivos deste projeto precisa manter esses arquivos abertos sob a
MPL 2.0 e o aviso de copyright. Copyright (c) 2026 Enrico Spanier.
