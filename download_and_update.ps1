# PowerShell script to download images and update references
$urls = @(
    @{ url = 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=1800&q=80'; file = 'images/analytics.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=1800&q=80'; file = 'images/prototype.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=1800&q=80'; file = 'images/event.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=1800&q=80'; file = 'images/articles.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1531746790731-6c087fecd65a?auto=format&fit=crop&w=800&q=80'; file = 'images/ai-assistant.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=800&q=80'; file = 'images/chatbot.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80'; file = 'images/dashboard.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1553877522-43269d4ea984?auto=format&fit=crop&w=800&q=80'; file = 'images/inquiry.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=1800&q=80'; file = 'images/contact-bg.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1576091160550-2173dba999ef?auto=format&fit=crop&w=900&q=80'; file = 'images/healthcare.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1556742502-ec7c0e9f34b1?auto=format&fit=crop&w=900&q=80'; file = 'images/retail.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=900&q=80'; file = 'images/education.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1560264280-88b68371db39?auto=format&fit=crop&w=900&q=80'; file = 'images/finance.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1557804506-669a67965ba0?auto=format&fit=crop&w=900&q=80'; file = 'images/enterprise.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1559136555-9303baea8ebd?auto=format&fit=crop&w=1200&q=80'; file = 'images/demo.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=600&q=80'; file = 'images/workshop.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=600&q=80'; file = 'images/developers.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&w=600&q=80'; file = 'images/meeting.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=700&q=80'; file = 'images/planning.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=700&q=80'; file = 'images/seminar.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?auto=format&fit=crop&w=700&q=80'; file = 'images/briefing.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80'; file = 'images/maya.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80'; file = 'images/daniel.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80'; file = 'images/priya.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=400&q=80'; file = 'images/oliver.jpg' }
    @{ url = 'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=400&q=80'; file = 'images/sarah.jpg' }
)

Write-Host "Starting download of $($urls.Count) images..."
$ProgressPreference = 'SilentlyContinue'
$downloaded = 0

foreach ($item in $urls) {
    $outputFile = $item.file
    
    if (Test-Path $outputFile) {
        Write-Host "✓ Already exists: $(Split-Path $outputFile -Leaf)"
        continue
    }
    
    try {
        Write-Host "Downloading $(Split-Path $outputFile -Leaf)..."
        Invoke-WebRequest -Uri $item.url -OutFile $outputFile -TimeoutSec 60 -UserAgent "Mozilla/5.0"
        Write-Host "  ✓ Done"
        $downloaded++
    } catch {
        Write-Host "  ✗ Failed: $($_.Exception.Message)"
    }
}

Write-Host "`nDownloaded $downloaded images."
Write-Host "`nUpdating file references..."

# Update index.html
$files = @('index.html', 'services.html', 'projects.html', 'events.html', 'articles.html')
foreach ($f in $files) {
    if (Test-Path $f) {
        $c = Get-Content $f -Raw -Encoding UTF8
        $orig = $c
        foreach ($item in $urls) {
            $c = $c -replace [regex]::Escape($item.url), $item.file
        }
        if ($c -ne $orig) {
            Set-Content $f -Value $c -Encoding UTF8
            Write-Host "✓ Updated $f"
        }
    }
}

# Update styles.css
if (Test-Path 'styles.css') {
    $c = Get-Content 'styles.css' -Raw -Encoding UTF8
    $orig = $c
    foreach ($item in $urls) {
        $c = $c -replace [regex]::Escape($item.url), $item.file
    }
    if ($c -ne $orig) {
        Set-Content 'styles.css' -Value $c -Encoding UTF8
        Write-Host "✓ Updated styles.css"
    }
}

Write-Host "`nComplete!"
