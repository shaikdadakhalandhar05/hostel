$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:8000/")
$listener.Start()
Write-Host "Server listening on http://localhost:8000/"

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $req = $context.Request
        $res = $context.Response
        
        $path = $req.Url.LocalPath
        if ($path -eq "/") { $path = "/hostel-management.html" }
        
        $fullPath = Join-Path $PWD.Path $path.Replace("/", "\")
        
        Write-Host "Requested ($($req.HttpMethod)): $path -> $fullPath"
        
        if (Test-Path $fullPath -PathType Leaf) {
            $content = [System.IO.File]::ReadAllBytes($fullPath)
            
            if ($fullPath -match "\.html$") { $res.ContentType = "text/html; charset=utf-8" }
            elseif ($fullPath -match "\.css$") { $res.ContentType = "text/css" }
            elseif ($fullPath -match "\.js$") { $res.ContentType = "application/javascript" }
            
            $res.ContentLength64 = $content.Length
            $res.OutputStream.Write($content, 0, $content.Length)
        } else {
            $res.StatusCode = 404
            $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
            $res.ContentLength64 = $msg.Length
            $res.OutputStream.Write($msg, 0, $msg.Length)
        }
        $res.Close()
    } catch {
        Write-Host "Exception: $_"
    }
}
