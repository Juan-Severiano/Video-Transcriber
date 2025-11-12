#!/usr/bin/env ruby
# frozen_string_literal: true

require 'gemini-ai'
require 'optparse'
require 'fileutils'
require 'base64'
require 'tmpdir'

class VideoTranscriber
  def initialize(api_key)
    @client = Gemini.new(
      credentials: {
        service: 'generative-language-api',
        api_key: api_key
      },
      options: {
        model: 'gemini-2.5-pro',
        server_sent_events: true
      }
    )
  end

  def check_ffmpeg
    system('which ffmpeg > /dev/null 2>&1')
  end

  def extract_audio(video_path)
    unless check_ffmpeg
      puts "⚠️  FFmpeg não encontrado. Instalando é recomendado para melhor performance."
      puts "📦 Instale com: brew install ffmpeg"
      puts "🔄 Continuando com o vídeo completo (mais lento)..."
      return nil
    end

    # Cria arquivo temporário para o áudio
    temp_audio = "#{Dir.tmpdir}/transcribe_audio_#{Time.now.to_i}.mp3"
    
    puts "🎵 Extraindo áudio do vídeo..."
    
    # Extrai apenas o áudio em MP3 com boa qualidade
    command = [
      'ffmpeg',
      '-i', video_path,
      '-vn',                    # Sem vídeo
      '-acodec', 'libmp3lame',  # Codec MP3
      '-b:a', '128k',           # Bitrate de áudio
      '-ar', '44100',           # Sample rate
      '-y',                     # Sobrescrever
      temp_audio,
      '2>&1'                    # Redirecionar stderr
    ].join(' ')

    success = system(command + ' > /dev/null')

    if success && File.exist?(temp_audio)
      audio_size_mb = (File.size(temp_audio) / 1024.0 / 1024.0).round(2)
      puts "✅ Áudio extraído: #{audio_size_mb} MB"
      return temp_audio
    else
      puts "⚠️  Não foi possível extrair o áudio, usando vídeo completo..."
      return nil
    end
  rescue StandardError => e
    puts "⚠️  Erro ao extrair áudio: #{e.message}"
    puts "🔄 Continuando com o vídeo completo..."
    return nil
  end

  def transcribe(video_path, output_path: nil, language: 'pt-BR')
    unless File.exist?(video_path)
      puts "❌ Erro: Arquivo não encontrado: #{video_path}"
      exit 1
    end

    # Verifica o tamanho do arquivo
    file_size = File.size(video_path)
    file_size_mb = (file_size / 1024.0 / 1024.0).round(2)
    
    puts "📹 Processando vídeo: #{video_path}"
    puts "📊 Tamanho original: #{file_size_mb} MB"
    
    # Tenta extrair apenas o áudio
    audio_file = extract_audio(video_path)
    file_to_process = audio_file || video_path
    is_audio_only = !audio_file.nil?
    
    # Verifica o tamanho do arquivo a processar
    process_size = File.size(file_to_process)
    process_size_mb = (process_size / 1024.0 / 1024.0).round(2)
    
    if is_audio_only
      reduction = ((1 - process_size_mb / file_size_mb) * 100).round(1)
      puts "📊 Tamanho do áudio: #{process_size_mb} MB (redução de #{reduction}%)"
    end
    
    # Aviso para arquivos grandes
    if process_size_mb > 20
      puts "⚠️  Arquivo grande detectado! Isso pode levar alguns minutos..."
      puts "⚠️  A API do Gemini tem limites de tamanho (~20MB recomendado)"
    end
    
    puts "🔄 Lendo arquivo..."

    begin
      # Lê o arquivo (áudio ou vídeo) e converte para base64
      data = File.binread(file_to_process)
      puts "🔄 Codificando para base64..."
      data_base64 = Base64.strict_encode64(data)
      puts "🔄 Enviando para o Gemini..."
      
      # Determina o mime type
      mime_type = is_audio_only ? 'audio/mpeg' : get_mime_type(video_path)
      
      prompt = if language == 'pt-BR'
                 <<~PROMPT
                 Você é um assistente especializado em transcrição e revisão de conteúdo técnico.
                 
                 Sua tarefa é transcrever o áudio deste #{is_audio_only ? 'arquivo de áudio' : 'vídeo'} em português com alta precisão, aplicando as seguintes regras:
                 
                 **REGRAS DE TRANSCRIÇÃO:**
                 
                 1. **Correção de Termos Técnicos de TI:**
                    - Corrija a grafia de termos técnicos para o padrão correto
                    - Exemplos: "github" → "GitHub", "javascript" → "JavaScript", "react" → "React", "node" → "Node.js"
                    - Mantenha nomes de tecnologias, linguagens e ferramentas com capitalização correta
                    - Use termos em inglês quando apropriado (não traduza nomes de tecnologias)
                 
                 2. **Remoção de Vícios de Linguagem:**
                    - Remova completamente: "né", "né?", "tá", "ok?", "blz?", "beleza?", "tipo assim", "aí", "então" (quando usado como preenchimento)
                    - Remova repetições desnecessárias de palavras
                    - Remova hesitações como "é...", "hum...", "ah..."
                 
                 3. **Formatação e Clareza:**
                    - Organize o texto em parágrafos coerentes
                    - Use pontuação adequada
                    - Mantenha a fluidez natural da fala, mas torne o texto mais limpo e profissional
                 
                 4. **Fidelidade ao Conteúdo:**
                    - NÃO altere o significado original
                    - NÃO adicione informações que não estão no áudio
                    - Mantenha a ordem e a estrutura do conteúdo original
                 
                 Retorne APENAS a transcrição limpa e corrigida, sem introduções, comentários ou anotações adicionais.
                 PROMPT
               else
                 <<~PROMPT
                 You are a specialized assistant in technical content transcription and revision.
                 
                 Your task is to transcribe the audio from this #{is_audio_only ? 'audio file' : 'video'} in English with high precision, applying the following rules:
                 
                 **TRANSCRIPTION RULES:**
                 
                 1. **Technical IT Terms Correction:**
                    - Correct the spelling of technical terms to the standard format
                    - Examples: "github" → "GitHub", "javascript" → "JavaScript", "react" → "React"
                    - Keep technology, language, and tool names with correct capitalization
                 
                 2. **Remove Filler Words:**
                    - Completely remove: "um", "uh", "like", "you know", "okay?", "right?"
                    - Remove unnecessary word repetitions
                    - Remove hesitations
                 
                 3. **Formatting and Clarity:**
                    - Organize text in coherent paragraphs
                    - Use proper punctuation
                    - Keep natural speech flow but make text cleaner and professional
                 
                 4. **Content Fidelity:**
                    - DO NOT change the original meaning
                    - DO NOT add information not in the audio
                    - Keep the order and structure of the original content
                 
                 Return ONLY the clean and corrected transcription, without introductions, comments or additional annotations.
                 PROMPT
               end

      result = @client.stream_generate_content({
        contents: [
          {
            role: 'user',
            parts: [
              { text: prompt },
              {
                inline_data: {
                  mime_type: mime_type,
                  data: data_base64
                }
              }
            ]
          }
        ]
      })

      transcription = ""
      
      result.each do |event|
        if event.dig('candidates', 0, 'content', 'parts')
          event['candidates'][0]['content']['parts'].each do |part|
            if part['text']
              transcription += part['text']
              print part['text']
            end
          end
        end
      end

      puts "\n\n✅ Transcrição concluída!"
      
      # Gera o relatório de melhoria
      puts "\n🤖 Gerando relatório de análise e sugestões de melhoria..."
      report = generate_report(transcription, language)
      puts "✅ Relatório gerado!"

      # Cria o conteúdo final em Markdown
      final_content = create_markdown_output(transcription, report, video_path)

      # Salva em arquivo se especificado
      if output_path
        File.write(output_path, final_content)
        puts "💾 Arquivo salvo em: #{output_path}"
      end

      transcription
    rescue Errno::ENOENT => e
      puts "\n❌ Erro: Arquivo não encontrado - #{e.message}"
      exit 1
    rescue Errno::ENOMEM, NoMemoryError => e
      puts "\n❌ Erro: Memória insuficiente para processar este arquivo"
      puts "💡 Dica: Tente comprimir o vídeo ou usar um arquivo menor"
      puts "   Detalhes: #{e.message}"
      exit 1
    rescue StandardError => e
      puts "\n❌ Erro ao transcrever: #{e.message}"
      puts "\n💡 Possíveis causas:"
      puts "   - Arquivo muito grande (limite da API Gemini: ~20MB recomendado)"
      puts "   - Formato de vídeo não suportado"
      puts "   - Problemas de conectividade"
      puts "   - Cota da API excedida"
      puts "\n💡 Sugestões:"
      puts "   - Instale FFmpeg para extrair apenas o áudio: brew install ffmpeg"
      puts "   - Comprima o vídeo antes de enviar"
      puts "   - Verifique sua conexão com a internet"
      puts "   - Verifique os limites da sua API key"
      puts e.backtrace.join("\n") if ENV['DEBUG']
      exit 1
    ensure
      # Limpa o arquivo temporário de áudio se foi criado
      if audio_file && File.exist?(audio_file)
        File.delete(audio_file)
        puts "🧹 Arquivo temporário removido"
      end
    end
  end

  def generate_report(transcription_text, language)
    puts "🔄 Analisando conteúdo..."
    
    report_prompt = if language == 'pt-BR'
                      <<~PROMPT
                      Você é um consultor especializado em comunicação técnica e produção de conteúdo educacional sobre tecnologia.
                      
                      Analise a seguinte transcrição de um vídeo/áudio técnico e forneça um relatório detalhado de melhoria:
                      
                      ---
                      #{transcription_text}
                      ---
                      
                      **FORNEÇA UM RELATÓRIO COMPLETO COM:**
                      
                      ## 1. 📊 Análise Geral
                      - Qualidade geral do conteúdo (0-10)
                      - Principais pontos fortes
                      - Principais áreas de melhoria
                      
                      ## 2. 🗣️ Problemas de Comunicação Detectados
                      Liste especificamente:
                      - Vícios de linguagem encontrados (se houver)
                      - Repetições desnecessárias
                      - Problemas de clareza ou ambiguidade
                      - Uso inadequado de termos técnicos
                      
                      ## 3. 💡 Sugestões de Melhoria
                      
                      ### Estrutura e Organização
                      - Como melhorar a estrutura do roteiro
                      - Sugestões de organização de tópicos
                      
                      ### Exemplos e Demonstrações
                      - Avaliação dos exemplos apresentados
                      - Sugestões de exemplos mais eficazes
                      - Ideias para demonstrações práticas
                      
                      ### Linguagem e Comunicação
                      - Como tornar a comunicação mais clara
                      - Sugestões de termos técnicos mais precisos
                      - Como melhorar o engajamento
                      
                      ## 4. ✅ Checklist de Melhorias Prioritárias
                      Liste as 5-7 ações mais importantes a serem tomadas para melhorar o conteúdo.
                      
                      ## 5. 🎯 Recomendações Específicas
                      Forneça pelo menos 3 exemplos concretos de trechos que podem ser melhorados, mostrando:
                      - **Antes:** [trecho original]
                      - **Depois:** [versão melhorada]
                      - **Por quê:** [explicação da melhoria]
                      
                      Seja específico, construtivo e prático nas suas sugestões.
                      PROMPT
                    else
                      <<~PROMPT
                      You are a consultant specialized in technical communication and educational technology content production.
                      
                      Analyze the following transcription of a technical video/audio and provide a detailed improvement report:
                      
                      ---
                      #{transcription_text}
                      ---
                      
                      **PROVIDE A COMPLETE REPORT WITH:**
                      
                      ## 1. 📊 General Analysis
                      - Overall content quality (0-10)
                      - Main strengths
                      - Main areas for improvement
                      
                      ## 2. 🗣️ Communication Problems Detected
                      List specifically:
                      - Filler words found (if any)
                      - Unnecessary repetitions
                      - Clarity or ambiguity issues
                      - Inappropriate use of technical terms
                      
                      ## 3. 💡 Improvement Suggestions
                      
                      ### Structure and Organization
                      - How to improve script structure
                      - Topic organization suggestions
                      
                      ### Examples and Demonstrations
                      - Evaluation of presented examples
                      - Suggestions for more effective examples
                      - Ideas for practical demonstrations
                      
                      ### Language and Communication
                      - How to make communication clearer
                      - Suggestions for more precise technical terms
                      - How to improve engagement
                      
                      ## 4. ✅ Priority Improvements Checklist
                      List the 5-7 most important actions to improve the content.
                      
                      ## 5. 🎯 Specific Recommendations
                      Provide at least 3 concrete examples of sections that can be improved, showing:
                      - **Before:** [original excerpt]
                      - **After:** [improved version]
                      - **Why:** [explanation of improvement]
                      
                      Be specific, constructive and practical in your suggestions.
                      PROMPT
                    end

    result = @client.stream_generate_content({
      contents: [
        {
          role: 'user',
          parts: [
            { text: report_prompt }
          ]
        }
      ]
    })

    report = ""
    result.each do |event|
      if event.dig('candidates', 0, 'content', 'parts')
        event['candidates'][0]['content']['parts'].each do |part|
          if part['text']
            report += part['text']
          end
        end
      end
    end

    report
  rescue StandardError => e
    puts "⚠️  Erro ao gerar relatório: #{e.message}"
    "⚠️ Não foi possível gerar o relatório de análise."
  end

  def create_markdown_output(transcription, report, video_path)
    timestamp = Time.now.strftime("%d/%m/%Y às %H:%M")
    
    <<~MARKDOWN
    # 📹 Transcrição de Vídeo
    
    **Arquivo:** `#{File.basename(video_path)}`  
    **Data:** #{timestamp}  
    **Gerado por:** Video Transcriber - Gemini AI
    
    ---
    
    ## 📝 Transcrição
    
    #{transcription}
    
    ---
    
    # 🤖 Relatório de Análise e Melhorias
    
    #{report}
    
    ---
    
    *Relatório gerado automaticamente pelo Video Transcriber usando Gemini AI*
    MARKDOWN
  end

  private

  def get_mime_type(file_path)
    extension = File.extname(file_path).downcase
    case extension
    when '.mp4'
      'video/mp4'
    when '.mov'
      'video/quicktime'
    when '.avi'
      'video/x-msvideo'
    when '.mkv'
      'video/x-matroska'
    when '.webm'
      'video/webm'
    when '.flv'
      'video/x-flv'
    else
      'video/mp4' # default
    end
  end
end

# CLI
def main
  options = {
    language: 'pt-BR'
  }

  parser = OptionParser.new do |opts|
    opts.banner = "Uso: ruby video_transcriber.rb [opções] <arquivo_video>"
    opts.separator ""
    opts.separator "Opções:"

    opts.on("-o", "--output ARQUIVO", "Arquivo de saída para a transcrição") do |o|
      options[:output] = o
    end

    opts.on("-l", "--language IDIOMA", "Idioma da transcrição (padrão: pt-BR)") do |l|
      options[:language] = l
    end

    opts.on("-k", "--api-key KEY", "Chave API do Gemini (ou use GEMINI_API_KEY env var)") do |k|
      options[:api_key] = k
    end

    opts.on("-h", "--help", "Mostra esta mensagem") do
      puts opts
      exit
    end
  end

  parser.parse!

  if ARGV.empty?
    puts parser
    exit 1
  end

  video_path = ARGV[0]

  # Obtém a API key
  api_key = options[:api_key] || ENV['GEMINI_API_KEY']
  
  unless api_key
    puts "❌ Erro: API key não fornecida!"
    puts "Use a opção -k ou defina a variável de ambiente GEMINI_API_KEY"
    exit 1
  end

  # Define output path padrão se não especificado
  output_path = options[:output] || "#{File.basename(video_path, '.*')}_transcription.md"

  puts "🚀 Video Transcriber - Gemini AI"
  puts "=" * 50

  transcriber = VideoTranscriber.new(api_key)
  transcriber.transcribe(video_path, output_path: output_path, language: options[:language])
end

main if __FILE__ == $PROGRAM_NAME
