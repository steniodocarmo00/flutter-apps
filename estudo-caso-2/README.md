# 📷 Detector de Bordas

Aplicativo mobile desenvolvido em **Flutter** para a disciplina de Laboratório de Programação Mobile — Ciência da Computação, 1º Bimestre.

O app permite capturar uma foto pela câmera do celular e visualizar versões processadas da imagem: tons de cinza, detecção de bordas com o Operador Sobel e binarização por threshold ajustável em tempo real.

---

## ✨ Funcionalidades

- 📸 Captura de imagem pela câmera do dispositivo
- 🖤 Conversão para tons de cinza (fórmula ITU-R BT.601: Y = 0.299R + 0.587G + 0.114B)
- 🔲 Detecção de bordas com **Operador Sobel** (gradiente de magnitude)
- 🎚️ Binarização com **threshold ajustável em tempo real** via slider (0–255)
- 📍 Registro automático de **data, hora e localização GPS** da foto
- 💾 Salvamento da imagem processada na galeria do dispositivo
- ℹ️ Informações detalhadas sobre cada técnica de processamento aplicada

---

## 🗂️ Estrutura do Projeto

```
detector_bordas/
├── lib/
│   ├── main.dart                          # Inicialização do app
│   ├── screens/
│   │   ├── capture_screen.dart            # Tela de captura da câmera
│   │   └── result_screen.dart             # Tela de resultados (4 abas)
│   └── services/
│       ├── image_processing_service.dart  # Algoritmos: Sobel, cinza, threshold
│       └── location_service.dart          # Serviço de GPS
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml            # Permissões do app
├── pubspec.yaml                           # Dependências
└── README.md
```

---

## 🛠️ Versões Utilizadas

### Flutter & Dart
| Ferramenta | Versão |
|---|---|
| Flutter | 3.41.9 (channel stable) |
| Dart | 3.11.5 |
| DevTools | 2.54.2 |

### Android
| Ferramenta | Versão |
|---|---|
| Android SDK | 36.1.0 |
| Android Gradle Plugin (AGP) | 8.9.1 |
| Gradle | 8.11.1 |
| Kotlin | 2.1.0 |
| Java (JDK) | OpenJDK 21.0.10 (bundled com Android Studio) |
| minSdk | 21 (Android 5.0) |
| targetSdk | 34 (Android 14) |
| compileSdk | 34 |

### Dependências (pubspec.yaml)
| Pacote | Versão | Uso |
|---|---|---|
| `image_picker` | ^1.1.2 | Captura de imagem pela câmera |
| `image` | ^4.2.0 | Processamento de pixels (Sobel, cinza, threshold) |
| `geolocator` | ^13.0.2 | Localização GPS |
| `permission_handler` | ^11.3.1 | Gerenciamento de permissões |
| `gallery_saver_plus` | ^3.2.4 | Salvar imagem na galeria |
| `path_provider` | ^2.1.4 | Diretório temporário para salvar arquivos |
| `intl` | ^0.19.0 | Formatação de data e hora |

### IDE
| Ferramenta | Versão |
|---|---|
| Android Studio | Meerkat (mais recente na época) |
| Plugin Flutter | Mais recente disponível |
| Plugin Dart | Mais recente disponível |

---

## ⚙️ Guia de Configuração do Zero

Siga este guia para rodar o projeto em qualquer computador.

### 1. Instalar o Flutter

1. Acesse [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install) e escolha seu sistema operacional
2. Extraia o Flutter em uma pasta sem espaços e sem caracteres especiais
   - ✅ Recomendado: `C:\develop\flutter` (Windows) ou `~/flutter` (Mac/Linux)
   - ❌ Evite: `C:\Program Files\flutter` ou pastas com acento
3. Adicione `flutter/bin` ao **PATH** do sistema
4. Verifique a instalação:
```bash
flutter --version
```

### 2. Instalar o Android Studio

1. Baixe em [developer.android.com/studio](https://developer.android.com/studio)
2. Durante a instalação, marque:
   - ✅ Android SDK
   - ✅ Android SDK Platform
   - ✅ Android Virtual Device
3. Abra o Android Studio e instale os plugins:
   - **File → Settings → Plugins** → pesquise **Flutter** → instale
   - O plugin **Dart** é instalado automaticamente junto

### 3. Configurar o Flutter SDK no Android Studio

1. **File → Settings → Languages & Frameworks → Flutter**
2. No campo **Flutter SDK path**, aponte para a pasta onde extraiu o Flutter (ex: `C:\develop\flutter`)
3. O campo **Dart SDK path** preencherá automaticamente
4. Clique **Apply → OK**

### 4. Instalar o Android SDK Command-line Tools

1. **File → Settings → Languages & Frameworks → Android SDK**
2. Aba **SDK Tools**
3. Marque **Android SDK Command-line Tools (latest)**
4. Clique **Apply → OK** e aguarde instalar

### 5. Aceitar as licenças do Android

No terminal:
```bash
flutter doctor --android-licenses
```
Digite `y` e Enter em todas as perguntas.

### 6. Criar um emulador Android

1. **Tools → Device Manager → + → Create Virtual Device**
2. Escolha **Pixel 8 → Next**
3. Escolha **API 34 (Android 14) → Next → Finish**
4. Clique no ▶ para iniciar o emulador

### 7. Verificar a instalação

```bash
flutter doctor
```
Os itens que precisam estar com ✅ para rodar o projeto:
- Flutter
- Android toolchain
- Connected device

---

## 🚀 Como Rodar o Projeto

### Passo 1 — Clonar ou baixar o projeto

Se for via Git:
```bash
git clone <url-do-repositorio>
cd detector_bordas
```

Se for via ZIP: extraia a pasta e abra o terminal dentro dela.

### Passo 2 — Instalar as dependências

```bash
flutter pub get
```

### Passo 3 — Iniciar o emulador

Abra o **Device Manager** no Android Studio e inicie o emulador. Ou conecte um celular físico com **Depuração USB** ativada.

### Passo 4 — Rodar o app

```bash
flutter run
```

Na primeira execução pode demorar 5–15 minutos para baixar o Gradle e as dependências. As execuções seguintes são muito mais rápidas.

---

## 📱 Testando no Celular Físico (Recomendado)

A câmera do emulador é simulada. Para uma experiência real, use seu celular:

1. No Android: **Configurações → Sobre o telefone** → toque **7 vezes em "Número da versão"**
2. Vá em **Opções do desenvolvedor → ative Depuração USB**
3. Conecte o cabo USB no computador
4. Confirme a permissão que aparecer no celular
5. Rode `flutter run` — o celular aparecerá como dispositivo disponível

---

## 🔧 Solução de Problemas Comuns

| Erro | Solução |
|---|---|
| `flutter: command not found` | Adicione `flutter/bin` ao PATH do sistema |
| `Dart SDK is not configured` | Configure o caminho do Flutter em File → Settings → Flutter |
| `Gradle version incompatible` | Atualize a versão no `gradle-wrapper.properties` conforme a tabela de compatibilidade |
| `cmdline-tools component is missing` | Instale via Android Studio → SDK Tools → Android SDK Command-line Tools |
| `No location permissions defined` | Verifique se o `AndroidManifest.xml` contém as permissões `ACCESS_FINE_LOCATION` e `ACCESS_COARSE_LOCATION` |
| `flutter pub get` com erro | Delete a pasta `.dart_tool` e rode `flutter clean && flutter pub get` |
| Build demorado na primeira vez | Normal — o Gradle está baixando dependências. Aguarde. |

---

## 📋 Permissões Necessárias (Android)

| Permissão | Motivo |
|---|---|
| `CAMERA` | Capturar fotos |
| `ACCESS_FINE_LOCATION` | GPS preciso para registrar localização |
| `ACCESS_COARSE_LOCATION` | GPS aproximado (fallback) |
| `READ_MEDIA_IMAGES` | Salvar na galeria (Android 13+) |
| `WRITE_EXTERNAL_STORAGE` | Salvar na galeria (Android ≤ 9) |
| `READ_EXTERNAL_STORAGE` | Acesso à galeria (Android ≤ 12) |

---

## 👥 Equipe

Desenvolvido para a disciplina **Laboratório de Programação Mobile** — Ciência da Computação, 1º Bimestre.
