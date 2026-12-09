param(
    [Parameter(Mandatory=$true)][string]$Title,
    [Parameter(Mandatory=$true)][string]$ContentHtml,
    [switch]$PublishLive
)

$clientId     = $env:BLOGGER_CLIENT_ID
$clientSecret = $env:BLOGGER_CLIENT_SECRET
$refreshToken = $env:BLOGGER_REFRESH_TOKEN
$blogId       = $env:BLOGGER_BLOG_ID

if (-not $clientId -or -not $clientSecret -or -not $refreshToken -or -not $blogId) {
    Write-Error "Missing one or more required environment variables: BLOGGER_CLIENT_ID, BLOGGER_CLIENT_SECRET, BLOGGER_REFRESH_TOKEN, BLOGGER_BLOG_ID."
    exit 1
}

$tokenBody = @{
    client_id     = $clientId
    client_secret = $clientSecret
    refresh_token = $refreshToken
    grant_type    = "refresh_token"
}
$tokenResp = Invoke-RestMethod -Uri "https://oauth2.googleapis.com/token" -Method Post -Body $tokenBody
$accessToken = $tokenResp.access_token

$isDraft = if ($PublishLive) { "false" } else { "true" }
$uri = "https://www.googleapis.com/blogger/v3/blogs/$blogId/posts/?isDraft=$isDraft"

$headers = @{
    Authorization  = "Bearer $accessToken"
    "Content-Type" = "application/json; charset=utf-8"
}
$postBody = @{
    kind    = "blogger#post"
    title   = $Title
    content = $ContentHtml
} | ConvertTo-Json -Depth 5

$result = Invoke-RestMethod -Uri $uri -Method Post -Headers $headers -Body $postBody
Write-Output "Success! Post ID: $($result.id) | URL: $($result.url) | Status: $($result.status)"
