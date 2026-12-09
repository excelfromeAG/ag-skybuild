[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Message,

    [string]$Link,

    [string]$ImagePath,

    [string]$GraphVersion = "v21.0",

    [switch]$Publish
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$pageId    = [Environment]::GetEnvironmentVariable("FB_PAGE_ID", "User")
$pageToken = [Environment]::GetEnvironmentVariable("FB_PAGE_ACCESS_TOKEN", "User")

if ([string]::IsNullOrWhiteSpace($pageId) -or [string]::IsNullOrWhiteSpace($pageToken)) {
    throw "Missing FB_PAGE_ID or FB_PAGE_ACCESS_TOKEN in Windows User environment variables."
}

if (-not [string]::IsNullOrWhiteSpace($ImagePath) -and -not (Test-Path $ImagePath)) {
    throw "Image file not found: $ImagePath"
}

$postType = if (-not [string]::IsNullOrWhiteSpace($ImagePath)) {
    "Photo Post (/$pageId/photos)"
} elseif (-not [string]::IsNullOrWhiteSpace($Link)) {
    "Link Post (/$pageId/feed)"
} else {
    "Text Post (/$pageId/feed)"
}

if (-not $Publish) {
    Write-Output "=== FACEBOOK POST DRY RUN / PREVIEW ==="
    Write-Output "Target Page ID : $pageId"
    Write-Output "Post Type      : $postType"
    if ($Link)      { Write-Output "Link           : $Link" }
    if ($ImagePath) { Write-Output "Image          : $ImagePath" }
    Write-Output "Message:"
    Write-Output "----------------------------------------"
    Write-Output $Message
    Write-Output "----------------------------------------"
    Write-Output "Re-run with -Publish after user approval to post live."
    exit 0
}

if (-not [string]::IsNullOrWhiteSpace($ImagePath)) {
    $uri = "https://graph.facebook.com/$GraphVersion/$pageId/photos"
    $fullImagePath = (Resolve-Path $ImagePath).Path

    Add-Type -AssemblyName System.Net.Http
    $httpClient = [System.Net.Http.HttpClient]::new()
    try {
        $multipart = [System.Net.Http.MultipartFormDataContent]::new()
        $multipart.Add([System.Net.Http.StringContent]::new($pageToken), "access_token")
        $multipart.Add([System.Net.Http.StringContent]::new($Message), "caption")

        $fileStream = [System.IO.File]::OpenRead($fullImagePath)
        try {
            $streamContent = [System.Net.Http.StreamContent]::new($fileStream)
            $multipart.Add($streamContent, "source", [System.IO.Path]::GetFileName($fullImagePath))

            $httpResponse = $httpClient.PostAsync($uri, $multipart).GetAwaiter().GetResult()
            $rawBody = $httpResponse.Content.ReadAsStringAsync().GetAwaiter().GetResult()
            if (-not $httpResponse.IsSuccessStatusCode) {
                throw "Facebook Graph API error ($($httpResponse.StatusCode)): $rawBody"
            }
            $response = $rawBody | ConvertFrom-Json
        }
        finally {
            $fileStream.Dispose()
        }
    }
    finally {
        $httpClient.Dispose()
    }
}
else {
    $uri = "https://graph.facebook.com/$GraphVersion/$pageId/feed"
    $body = @{
        message      = $Message
        access_token = $pageToken
    }
    if (-not [string]::IsNullOrWhiteSpace($Link)) {
        $body["link"] = $Link
    }

    try {
        $response = Invoke-RestMethod -Uri $uri -Method Post -Body $body
    }
    catch {
        $errDetail = $_.ErrorDetails.Message
        if ($errDetail) {
            throw "Facebook Graph API error: $errDetail"
        }
        throw
    }
}

$postId = if ($response.post_id) { $response.post_id } else { $response.id }
$postUrl = if ($postId -match "_") {
    $parts = $postId -split "_"
    "https://www.facebook.com/$($parts[0])/posts/$($parts[1])"
} else {
    "https://www.facebook.com/$pageId/posts/$postId"
}

[PSCustomObject]@{
    Status   = "PUBLISHED"
    PostType = $postType
    PostID   = $postId
    PostURL  = $postUrl
} | Format-List
