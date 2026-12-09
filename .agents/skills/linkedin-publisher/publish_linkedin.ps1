[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Message,

    [string]$Link,

    [string]$LinkTitle,

    [string]$LinkDescription,

    [string]$ImagePath,

    [string]$AltText,

    [string]$ApiVersion = "202611",

    [switch]$Publish
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$rawOrgId    = [Environment]::GetEnvironmentVariable("LINKEDIN_ORG_ID", "User")
$accessToken = [Environment]::GetEnvironmentVariable("LINKEDIN_ACCESS_TOKEN", "User")

if ([string]::IsNullOrWhiteSpace($rawOrgId) -or [string]::IsNullOrWhiteSpace($accessToken)) {
    throw "Missing LINKEDIN_ORG_ID or LINKEDIN_ACCESS_TOKEN in Windows User environment variables."
}

$orgUrn = if ($rawOrgId -match "^urn:li:organization:") {
    $rawOrgId.Trim()
} else {
    "urn:li:organization:$($rawOrgId.Trim())"
}

if (-not [string]::IsNullOrWhiteSpace($ImagePath) -and -not (Test-Path $ImagePath)) {
    throw "Image file not found: $ImagePath"
}

$postType = if (-not [string]::IsNullOrWhiteSpace($Link)) {
    if (-not [string]::IsNullOrWhiteSpace($ImagePath)) {
        "Article Post with Thumbnail (/rest/images + /rest/posts)"
    } else {
        "Article Post (/rest/posts)"
    }
} elseif (-not [string]::IsNullOrWhiteSpace($ImagePath)) {
    "Image Post (/rest/images + /rest/posts)"
} else {
    "Text Post (/rest/posts)"
}

if (-not $Publish) {
    Write-Output "=== LINKEDIN POST DRY RUN / PREVIEW ==="
    Write-Output "Target Org URN : $orgUrn"
    Write-Output "API Version    : $ApiVersion"
    Write-Output "Post Type      : $postType"
    if ($Link)            { Write-Output "Link           : $Link" }
    if ($LinkTitle)       { Write-Output "Link Title     : $LinkTitle" }
    if ($LinkDescription) { Write-Output "Link Desc      : $LinkDescription" }
    if ($ImagePath)       { Write-Output "Image          : $ImagePath" }
    if ($AltText)         { Write-Output "Alt Text       : $AltText" }
    Write-Output "Message:"
    Write-Output "----------------------------------------"
    Write-Output $Message
    Write-Output "----------------------------------------"
    Write-Output "Re-run with -Publish after user approval to post live."
    exit 0
}

$commonHeaders = @{
    "Authorization"             = "Bearer $accessToken"
    "X-Restli-Protocol-Version" = "2.0.0"
    "Linkedin-Version"          = $ApiVersion
}

$imageUrn = $null
if (-not [string]::IsNullOrWhiteSpace($ImagePath)) {
    $initUri = "https://api.linkedin.com/rest/images?action=initializeUpload"
    $initBody = @{
        initializeUploadRequest = @{
            owner = $orgUrn
        }
    } | ConvertTo-Json -Depth 4

    try {
        $initResponse = Invoke-RestMethod -Uri $initUri -Method Post -Headers $commonHeaders -ContentType "application/json" -Body $initBody
    }
    catch {
        $errDetail = $_.ErrorDetails.Message
        if ($errDetail) {
            throw "LinkedIn Images API initializeUpload error: $errDetail"
        }
        throw
    }

    $uploadUrl = $initResponse.value.uploadUrl
    $imageUrn  = $initResponse.value.image
    if ([string]::IsNullOrWhiteSpace($uploadUrl) -or [string]::IsNullOrWhiteSpace($imageUrn)) {
        throw "LinkedIn Images API did not return uploadUrl and image URN."
    }

    $fullImagePath = (Resolve-Path $ImagePath).Path
    Add-Type -AssemblyName System.Net.Http
    $httpClient = [System.Net.Http.HttpClient]::new()
    try {
        $httpClient.DefaultRequestHeaders.Authorization = [System.Net.Http.Headers.AuthenticationHeaderValue]::new("Bearer", $accessToken)
        $fileStream = [System.IO.File]::OpenRead($fullImagePath)
        try {
            $streamContent = [System.Net.Http.StreamContent]::new($fileStream)
            $putResponse = $httpClient.PutAsync($uploadUrl, $streamContent).GetAwaiter().GetResult()
            if (-not $putResponse.IsSuccessStatusCode) {
                $rawPutErr = $putResponse.Content.ReadAsStringAsync().GetAwaiter().GetResult()
                throw "LinkedIn image binary upload failed ($($putResponse.StatusCode)): $rawPutErr"
            }
        }
        finally {
            $fileStream.Dispose()
        }
    }
    finally {
        $httpClient.Dispose()
    }
}

$payload = @{
    author     = $orgUrn
    commentary = $Message
    visibility = "PUBLIC"
    distribution = @{
        feedDistribution               = "MAIN_FEED"
        targetEntities                 = @()
        thirdPartyDistributionChannels = @()
    }
    lifecycleState            = "PUBLISHED"
    isReshareDisabledByAuthor = $false
}

if (-not [string]::IsNullOrWhiteSpace($Link)) {
    $articleObj = @{
        source = $Link
        title  = if (-not [string]::IsNullOrWhiteSpace($LinkTitle)) { $LinkTitle } else { $Link }
    }
    if (-not [string]::IsNullOrWhiteSpace($LinkDescription)) {
        $articleObj["description"] = $LinkDescription
    }
    if (-not [string]::IsNullOrWhiteSpace($imageUrn)) {
        $articleObj["thumbnail"] = $imageUrn
    }
    $payload["content"] = @{
        article = $articleObj
    }
}
elseif (-not [string]::IsNullOrWhiteSpace($imageUrn)) {
    $mediaObj = @{
        id = $imageUrn
    }
    if (-not [string]::IsNullOrWhiteSpace($AltText)) {
        $mediaObj["altText"] = $AltText
    }
    $payload["content"] = @{
        media = $mediaObj
    }
}

$postsUri = "https://api.linkedin.com/rest/posts"
$jsonBody = $payload | ConvertTo-Json -Depth 6

try {
    $webResponse = Invoke-WebRequest -Uri $postsUri -Method Post -Headers $commonHeaders -ContentType "application/json" -Body $jsonBody -UseBasicParsing
}
catch {
    $errDetail = $_.ErrorDetails.Message
    if ($errDetail) {
        throw "LinkedIn Posts API error: $errDetail"
    }
    throw
}

$postUrn = $webResponse.Headers["x-restli-id"]
if ($postUrn -is [System.Array]) {
    $postUrn = $postUrn[0]
}
$postUrl = if (-not [string]::IsNullOrWhiteSpace($postUrn)) {
    "https://www.linkedin.com/feed/update/$postUrn/"
} else {
    "https://www.linkedin.com/company/$($orgUrn -replace '^urn:li:organization:', '')/"
}

[PSCustomObject]@{
    Status   = "PUBLISHED"
    PostType = $postType
    PostURN  = $postUrn
    PostURL  = $postUrl
} | Format-List
