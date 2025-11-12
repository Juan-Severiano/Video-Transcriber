# Exemplo de uso do Video Transcriber

## 🚀 Início Rápido

1. **Obtenha sua API Key do Gemini:**
   - Acesse: https://aistudio.google.com/app/apikey
   - Crie uma nova chave API

2. **Configure a API Key:**
   ```bash
   export GEMINI_API_KEY='sua_chave_api_aqui'
   ```

3. **Execute a transcrição:**
   ```bash
   ./transcribe seu_video.mp4
   ```

## 📋 Comandos Comuns

### Transcrição simples
```bash
./transcribe video.mp4
```
Resultado: Cria `video_transcription.txt` com a transcrição em português

### Especificar arquivo de saída
```bash
./transcribe -o resultado.txt video.mp4
```

### Transcrição em inglês
```bash
./transcribe -l en-US video.mp4
```

### Usar API key diretamente
```bash
./transcribe -k AIza... video.mp4
```

### Comando completo
```bash
./transcribe -o transcricao.txt -l pt-BR -k AIza... meu_video.mp4
```

## 🎯 Formatos Suportados

- `.mp4` - Mais comum
- `.mov` - Apple QuickTime
- `.avi` - Microsoft AVI
- `.mkv` - Matroska
- `.webm` - WebM
- `.flv` - Flash Video

## ⚡ Dicas

1. **Arquivos grandes**: Podem levar mais tempo para processar
2. **Qualidade do áudio**: Afeta diretamente a qualidade da transcrição
3. **Idioma**: Configure o idioma correto para melhores resultados
4. **API Key**: Mantenha sua chave segura, não a compartilhe

## 🐛 Resolução de Problemas

### "API key não fornecida"
Solução:
```bash
export GEMINI_API_KEY='sua_chave'
```

### "Arquivo não encontrado"
Verifique o caminho do arquivo:
```bash
ls -la seu_video.mp4
```

### Erro de permissão
Torne o script executável:
```bash
chmod +x transcribe
```

### Gems não encontradas
Reinstale as dependências:
```bash
bundle install --path vendor/bundle
```

## 💡 Exemplos Práticos

### 1. Transcrever reunião gravada
```bash
./transcribe -o ata_reuniao.txt reuniao_2024.mp4
```

### 2. Transcrever vídeo de apresentação em inglês
```bash
./transcribe -l en-US -o presentation_notes.txt presentation.mp4
```

### 3. Transcrever múltiplos vídeos (script fish)
```fish
for video in *.mp4
    ./transcribe -o "$video.txt" "$video"
end
```

### 4. Com debug ativado
```bash
DEBUG=1 ./transcribe video.mp4
```
