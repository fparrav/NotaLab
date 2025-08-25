#!/bin/bash

# Script para poblar el wiki de NotaLab usando GitHub CLI
# Primero necesitas crear la página inicial manualmente en GitHub

echo "🚀 Poblando wiki de NotaLab..."

# Ir al directorio del proyecto
cd /Users/felipe/source-code/swift/NotaLab

# Eliminar directorio wiki temporal si existe
rm -rf NotaLab.wiki

# Clonar el repositorio wiki (debe existir al menos una página)
echo "📥 Clonando repositorio wiki..."
gh repo clone fparrav/NotaLab.wiki

# Cambiar al directorio del wiki
cd NotaLab.wiki

# Copiar todos los archivos markdown
echo "📂 Copiando archivos del wiki..."
cp ../wiki/*.md .

# Verificar archivos copiados
echo "📋 Archivos en el wiki:"
ls -la *.md

# Agregar archivos al git
echo "➕ Agregando archivos..."
git add .

# Hacer commit
echo "💾 Haciendo commit..."
git commit -m "📚 Add comprehensive NotaLab wiki documentation

- Add Home.md with project overview and navigation
- Add Setup-and-Installation.md with development setup guide  
- Add Technical-Architecture.md with system architecture details
- Add Core-Components.md with component documentation
- Add Chilean-Grading-System.md with educational system context
- Add Usage-Guide.md with complete user instructions
- Add Development-Guide.md with contributor guidelines
- Add Testing-Documentation.md with testing strategies

Total: 8 comprehensive documentation pages with 65KB+ content
Optimized for GitHub Wiki with internal navigation links"

# Push al repositorio
echo "🚀 Subiendo al repositorio..."
git push origin main

echo "✅ Wiki poblado exitosamente!"
echo "🌐 Visita: https://github.com/fparrav/NotaLab/wiki"

# Limpiar directorio temporal
cd ..
rm -rf NotaLab.wiki

echo "🧹 Limpieza completada"