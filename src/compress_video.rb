#!/usr/bin/env ruby
# frozen_string_literal: true

# Script para comprimir vídeos antes da transcrição

require 'optparse'

def check_ffmpeg
  system('which ffmpeg > /dev/null 2>&1')
end

def compress_video(input_file, output_file = nil)
  unless File.exist?(input_file)
    puts "❌ Erro: Arquivo não encontrado: #{input_file}"
    exit 1
  end

  unless check_ffmpeg
    puts "❌ FFmpeg não está instalado!"
    puts "📦 Instale com: brew install ffmpeg"
    exit 1
  end

  output_file ||= input_file.sub(/(\.[^.]+)$/, '_compressed\1')

  file_size_mb = (File.size(input_file) / 1024.0 / 1024.0).round(2)
  
  puts "🎬 Compressor de Vídeo"
  puts "=" * 50
  puts "📹 Arquivo original: #{input_file}"
  puts "📊 Tamanho original: #{file_size_mb} MB"
  puts "💾 Arquivo comprimido: #{output_file}"
  puts
  puts "🔄 Comprimindo vídeo (isso pode levar alguns minutos)..."
  puts

  # Comando FFmpeg para comprimir o vídeo mantendo boa qualidade de áudio
  # - Reduz resolução para 720p máximo
  # - Usa codec H.264 eficiente
  # - Mantém áudio em boa qualidade
  # - Otimiza para streaming
  command = [
    'ffmpeg',
    '-i', input_file,
    '-vf', 'scale=-2:\'min(720,ih)\'',  # Limita altura a 720p
    '-c:v', 'libx264',                  # Codec H.264
    '-crf', '28',                       # Quality (18-28, maior = menor arquivo)
    '-preset', 'medium',                # Balance entre velocidade e compressão
    '-c:a', 'aac',                      # Codec de áudio AAC
    '-b:a', '128k',                     # Bitrate de áudio
    '-movflags', '+faststart',          # Otimiza para streaming
    '-y',                               # Sobrescrever arquivo se existir
    output_file
  ].join(' ')

  success = system(command)

  puts

  if success && File.exist?(output_file)
    compressed_size_mb = (File.size(output_file) / 1024.0 / 1024.0).round(2)
    reduction = ((1 - compressed_size_mb / file_size_mb) * 100).round(1)
    
    puts "✅ Compressão concluída!"
    puts "📊 Tamanho original: #{file_size_mb} MB"
    puts "📊 Tamanho comprimido: #{compressed_size_mb} MB"
    puts "💾 Redução: #{reduction}%"
    puts
    puts "🎯 Agora você pode transcrever:"
    puts "   ./transcribe #{output_file}"
  else
    puts "❌ Erro ao comprimir o vídeo"
    exit 1
  end
end

# CLI
options = {}

parser = OptionParser.new do |opts|
  opts.banner = "Uso: ruby compress_video.rb [opções] <arquivo_video>"
  opts.separator ""
  opts.separator "Comprime um vídeo para facilitar o upload para o Gemini"
  opts.separator ""
  opts.separator "Opções:"

  opts.on("-o", "--output ARQUIVO", "Arquivo de saída (padrão: <original>_compressed.ext)") do |o|
    options[:output] = o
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

input_file = ARGV[0]
compress_video(input_file, options[:output])
