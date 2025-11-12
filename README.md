# Video Transcriber - Gemini AI

Uma aplicação CLI simples em Ruby para transcrição de vídeos usando a API do Google Gemini.

## 🚀 Funcionalidades

- ✅ Transcrição de vídeos em diversos formatos (MP4, MOV, AVI, MKV, WebM, FLV)
- ✅ Suporte para múltiplos idiomas
- ✅ Streaming da transcrição em tempo real
- ✅ Salvamento automático em arquivo de texto
- ✅ Interface CLI simples e intuitiva

## 📋 Pré-requisitos

- Ruby 2.7 ou superior
- Bundler
- Chave API do Google Gemini ([obtenha aqui](https://aistudio.google.com/app/apikey))

## 🔧 Instalação

1. Clone o repositório ou baixe os arquivos

2. Instale as dependências localmente:
```bash
bundle install --path vendor/bundle
```

Ou configure o Bundler para instalar localmente:
```bash
bundle config set path 'vendor/bundle'
bundle install
```

3. Configure sua API key do Gemini:
```bash
export GEMINI_API_KEY='sua_chave_api_aqui'
```

Ou crie um arquivo `.env`:
```bash
echo "GEMINI_API_KEY=sua_chave_api_aqui" > .env
```

## 💻 Uso

### Uso básico

Usando o script wrapper (recomendado):
```bash
./transcribe seu_video.mp4
```

Ou usando bundle exec diretamente:
```bash
bundle exec ruby video_transcriber.rb seu_video.mp4
```

### Com todas as opções

```bash
./transcribe -o transcricao.txt -l pt-BR -k SUA_API_KEY video.mp4
```

Ou:
```bash
bundle exec ruby video_transcriber.rb -o transcricao.txt -l pt-BR -k SUA_API_KEY video.mp4
```

### Opções disponíveis

- `-o, --output ARQUIVO` - Arquivo de saída para a transcrição (padrão: `<nome_video>_transcription.txt`)
- `-l, --language IDIOMA` - Idioma da transcrição (padrão: `pt-BR`)
- `-k, --api-key KEY` - Chave API do Gemini (ou use a variável de ambiente `GEMINI_API_KEY`)
- `-h, --help` - Mostra a mensagem de ajuda

## 📝 Exemplos

### Transcrever um vídeo em português

```bash
./transcribe meu_video.mp4
```

### Transcrever em inglês e salvar em arquivo específico

```bash
./transcribe -l en-US -o minha_transcricao.txt video.mp4
```

### Usar uma API key específica

```bash
./transcribe -k sua_api_key_aqui video.mov
```

## 🎬 Formatos de vídeo suportados

- MP4 (`.mp4`)
- MOV (`.mov`)
- AVI (`.avi`)
- MKV (`.mkv`)
- WebM (`.webm`)
- FLV (`.flv`)

## 🔍 Resolução de problemas

### Erro: API key não fornecida

Certifique-se de que você definiu a variável de ambiente `GEMINI_API_KEY` ou use a opção `-k`:

```bash
export GEMINI_API_KEY='sua_chave_aqui'
```

### Erro: Arquivo não encontrado

Verifique se o caminho do arquivo está correto e se o arquivo existe.

### Debug

Para ver informações detalhadas de erro, execute com a variável DEBUG:

```bash
DEBUG=1 ./transcribe video.mp4
```

Ou:

```bash
DEBUG=1 bundle exec ruby video_transcriber.rb video.mp4
```

## 📄 Licença

Este projeto é de código aberto e está disponível sob a licença MIT.

## 🤝 Contribuições

Contribuições são bem-vindas! Sinta-se à vontade para abrir issues ou pull requests.

## ⚠️ Notas

- A API do Gemini pode ter limites de taxa e tamanho de arquivo
- Arquivos de vídeo muito grandes podem levar mais tempo para processar
- A qualidade da transcrição depende da qualidade do áudio no vídeo
