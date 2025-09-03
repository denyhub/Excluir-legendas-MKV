#!/bin/bash

DIR="${1:-$(pwd)}"

find "$DIR" -type f -name "*.mkv" -print0 | while IFS= read -r -d '' f; do
    echo "🧹 Removendo legendas internas de: $(basename "$f")"
    
    # Lista os IDs de trilhas de legenda
    mapfile -t subtitle_ids < <(mkvmerge -i "$f" | grep 'subtitles' | sed -E 's/Track ID ([0-9]+):.*/\1/')
    
    if [ ${#subtitle_ids[@]} -eq 0 ]; then
        echo "⏭️ Nenhuma legenda encontrada, pulando."
        continue
    fi
    
    echo "📝 Encontradas ${#subtitle_ids[@]} trilha(s) de legenda: ${subtitle_ids[*]}"
    
    # Cria arquivo temporário
    temp_file="${f}.temp"
    
    # Usa --no-subtitles para remover TODAS as legendas
    if mkvmerge -o "$temp_file" --no-subtitles "$f"; then
        mv "$temp_file" "$f"
        echo "✅ Legendas removidas com sucesso!"
    else
        echo "⚠️ Erro ao remover legendas de: $(basename "$f")"
        rm -f "$temp_file"
    fi
done

echo "🏁 Concluído!"
