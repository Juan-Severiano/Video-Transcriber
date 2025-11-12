#!/usr/bin/env ruby
# frozen_string_literal: true

# Script de teste para verificar se a instalação está correta

puts "🧪 Testando instalação do Video Transcriber..."
puts "=" * 50
puts

# Verifica se as gems estão instaladas
begin
  require 'bundler/setup'
  require 'gemini-ai'
  require 'optparse'
  require 'base64'
  puts "✅ Todas as gems necessárias estão instaladas"
rescue LoadError => e
  puts "❌ Erro ao carregar gems: #{e.message}"
  puts "Execute: bundle install --path vendor/bundle"
  exit 1
end

# Verifica se a API key está configurada
api_key = ENV['GEMINI_API_KEY']
if api_key && !api_key.empty?
  puts "✅ GEMINI_API_KEY está configurada"
  puts "   (primeiros 10 caracteres: #{api_key[0..9]}...)"
else
  puts "⚠️  GEMINI_API_KEY não está configurada"
  puts "   Configure com: export GEMINI_API_KEY='sua_chave'"
end

puts
puts "🎉 Setup completo!"
puts
puts "Para usar a aplicação:"
puts "  ./transcribe seu_video.mp4"
puts
puts "Ou:"
puts "  bundle exec ruby video_transcriber.rb seu_video.mp4"
