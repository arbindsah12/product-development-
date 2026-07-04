$urls = @{
    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=1800&q=80' = 'images/analytics.jpg'
    'https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=1800&q=80' = 'images/prototype.jpg'
    'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=1800&q=80' = 'images/event.jpg'
    'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=1800&q=80' = 'images/articles.jpg'
    'https://images.unsplash.com/photo-1531746790731-6c087fecd65a?auto=format&fit=crop&w=800&q=80' = 'images/ai-assistant.jpg'
    'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=800&q=80' = 'images/chatbot.jpg'
    'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80' = 'images/dashboard.jpg'
    'https://images.unsplash.com/photo-1553877522-43269d4ea984?auto=format&fit=crop&w=800&q=80' = 'images/inquiry.jpg'
    'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=1800&q=80' = 'images/contact-bg.jpg'
    'https://images.unsplash.com/photo-1576091160550-2173dba999ef?auto=format&fit=crop&w=900&q=80' = 'images/healthcare.jpg'
    'https://images.unsplash.com/photo-1556742502-ec7c0e9f34b1?auto=format&fit=crop&w=900&q=80' = 'images/retail.jpg'
    'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=900&q=80' = 'images/education.jpg'
    'https://images.unsplash.com/photo-1560264280-88b68371db39?auto=format&fit=crop&w=900&q=80' = 'images/finance.jpg'
    'https://images.unsplash.com/photo-1557804506-669a67965ba0?auto=format&fit=crop&w=900&q=80' = 'images/enterprise.jpg'
    'https://images.unsplash.com/photo-1559136555-9303baea8ebd?auto=format&fit=crop&w=1200&q=80' = 'images/demo.jpg'
    'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=600&q=80' = 'images/workshop.jpg'
    'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=600&q=80' = 'images/developers.jpg'
    'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&w=600&q=80' = 'images/meeting.jpg'
    'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=700&q=80' = 'images/planning.jpg'
    'https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=700&q=80' = 'images/seminar.jpg'
    'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?auto=format&fit=crop&w=700&q=80' = 'images/briefing.jpg'
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80' = 'images/maya.jpg'
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80' = 'images/daniel.jpg'
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80' = 'images/priya.jpg'
    'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=400&q=80' = 'images/oliver.jpg'
    'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=400&q=80' = 'images/sarah.jpg'
}

Write-Host "Starting download of $($urls.Count) images..."
$downloaded = 0
$failed = 0

foreach ($url in $urls.Keys) {
    $outputFile = $urls[$url]
    
    if (Test-Path $outputFile) {
        Write-Host "✓ Already exists: $(Split-Path $outputFile -Leaf)"
        continue
    }
    
    try {
        Write-Host "Downloading $(Split-Path $outputFile -Leaf)..."
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $outputFile -TimeoutSec 30 -UserAgent "Mozilla/5.0"
        Write-Host "  ✓ Done"
        $downloaded++
    } catch {
        Write-Host "  ✗ Failed: $($_.Exception.Message.Substring(0, 60))"
        $failed++
    }
}

Write-Host "`nDownloaded: $downloaded, Failed: $failed"

# Now update HTML and CSS files
Write-Host "`nUpdating file references..."

$replacements = @{
    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=700&q=80' = 'images/analytics.jpg'
    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=1800&q=80' = 'images/analytics.jpg'
    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=800&q=80' = 'images/analytics.jpg'
    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=900&q=80' = 'images/analytics.jpg'
    'https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=700&q=80' = 'images/prototype.jpg'
    'https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=1800&q=80' = 'images/prototype.jpg'
    'https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=800&q=80' = 'images/prototype.jpg'
    'https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=900&q=80' = 'images/prototype.jpg'
    'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=700&q=80' = 'images/event.jpg'
    'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=1800&q=80' = 'images/event.jpg'
    'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=800&q=80' = 'images/event.jpg'
    'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=700&q=80' = 'images/articles.jpg'
    'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=1800&q=80' = 'images/articles.jpg'
    'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=800&q=80' = 'images/articles.jpg'
    'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=900&q=80' = 'images/articles.jpg'
    'https://images.unsplash.com/photo-1531746790731-6c087fecd65a?auto=format&fit=crop&w=800&q=80' = 'images/ai-assistant.jpg'
    'https://images.unsplash.com/photo-1531746790731-6c087fecd65a?auto=format&fit=crop&w=900&q=80' = 'images/ai-assistant.jpg'
    'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=800&q=80' = 'images/chatbot.jpg'
    'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80' = 'images/dashboard.jpg'
    'https://images.unsplash.com/photo-1553877522-43269d4ea984?auto=format&fit=crop&w=800&q=80' = 'images/inquiry.jpg'
    'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=1800&q=80' = 'images/contact-bg.jpg'
    'https://images.unsplash.com/photo-1576091160550-2173dba999ef?auto=format&fit=crop&w=900&q=80' = 'images/healthcare.jpg'
    'https://images.unsplash.com/photo-1556742502-ec7c0e9f34b1?auto=format&fit=crop&w=900&q=80' = 'images/retail.jpg'
    'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=900&q=80' = 'images/education.jpg'
    'https://images.unsplash.com/photo-1560264280-88b68371db39?auto=format&fit=crop&w=900&q=80' = 'images/finance.jpg'
    'https://images.unsplash.com/photo-1557804506-669a67965ba0?auto=format&fit=crop&w=900&q=80' = 'images/enterprise.jpg'
    'https://images.unsplash.com/photo-1559136555-9303baea8ebd?auto=format&fit=crop&w=1200&q=80' = 'images/demo.jpg'
    'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=600&q=80' = 'images/workshop.jpg'
    'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=600&q=80' = 'images/developers.jpg'
    'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&w=600&q=80' = 'images/meeting.jpg'
    'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=700&q=80' = 'images/planning.jpg'
    'https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=700&q=80' = 'images/seminar.jpg'
    'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?auto=format&fit=crop&w=700&q=80' = 'images/briefing.jpg'
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80' = 'images/maya.jpg'
    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80' = 'images/daniel.jpg'
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80' = 'images/priya.jpg'
    'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=400&q=80' = 'images/oliver.jpg'
    'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=400&q=80' = 'images/sarah.jpg'
}

$htmlFiles = @('index.html', 'services.html', 'projects.html', 'events.html', 'articles.html')
foreach ($file in $htmlFiles) {
    if (Test-Path $file) {
        $content = Get-Content $file -Raw -Encoding UTF8
        $original = $content
        
        foreach ($oldUrl in $replacements.Keys) {
            $newPath = $replacements[$oldUrl]
            $content = $content -replace [regex]::Escape($oldUrl), $newPath
        }
        
        if ($content -ne $original) {
            Set-Content $file -Value $content -Encoding UTF8
            Write-Host "✓ Updated $file"
        }
    }
}

if (Test-Path 'styles.css') {
    $cssContent = Get-Content 'styles.css' -Raw -Encoding UTF8
    $cssOriginal = $cssContent
    
    foreach ($oldUrl in $replacements.Keys) {
        $newPath = $replacements[$oldUrl]
        $cssContent = $cssContent -replace [regex]::Escape($oldUrl), $newPath
    }
    
    if ($cssContent -ne $cssOriginal) {
        Set-Content 'styles.css' -Value $cssContent -Encoding UTF8
        Write-Host "✓ Updated styles.css"
    }
}

Write-Host "`nComplete!"
