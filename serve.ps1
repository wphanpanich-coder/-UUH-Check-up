$port = 8081
$path = (Get-Location).Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Listening on http://localhost:$port/"

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $localFilePath = Join-Path $path $request.Url.LocalPath.Replace('/', '\').TrimStart('\')
        if ($localFilePath -eq $path -or $localFilePath -eq "$path\") {
            $localFilePath = Join-Path $path "index.html"
        }

        if (Test-Path $localFilePath -PathType Leaf) {
            $buffer = [System.IO.File]::ReadAllBytes($localFilePath)
            $response.ContentLength64 = $buffer.Length
            
            if ($localFilePath -match '\.html$') { $response.ContentType = 'text/html' }
            elseif ($localFilePath -match '\.css$') { $response.ContentType = 'text/css' }
            elseif ($localFilePath -match '\.js$') { $response.ContentType = 'application/javascript' }
            
            $response.OutputStream.Write($buffer, 0, $buffer.Length)
        } else {
            $response.StatusCode = 404
        }
        $response.Close()
    }
} finally {
    $listener.Stop()
}
