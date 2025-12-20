param(
    [Parameter(Mandatory=$true)]
    [ValidateRange(1, 25)]
    [int]$Day,
    
    # If not specified, fetch everything. If 1 or 2, fetch only that part.
    [Parameter(Mandatory=$false)]
    [ValidateSet(1, 2)]
    [int]$Part,
    
    [Parameter(Mandatory=$true)]
    [ValidateRange(2015, 2099)]
    [int]$Year,
    
    [Parameter(Mandatory=$false)]
    [string]$SessionCookie = $env:AOC_SESSION
)

# Error handling
$ErrorActionPreference = "Stop"

# Helper function to extract text between HTML tags
function Extract-TextBetweenTags {
    param(
        [string]$Html,
        [string]$StartTag,
        [string]$EndTag
    )
    
    $startIndex = $Html.IndexOf($StartTag)
    if ($startIndex -eq -1) { return "" }
    
    $startIndex += $StartTag.Length
    $endIndex = $Html.IndexOf($EndTag, $startIndex)
    if ($endIndex -eq -1) { return "" }
    
    return $Html.Substring($startIndex, $endIndex - $startIndex).Trim()
}

# Helper function to extract text from HTML article
function Extract-ArticleContent {
    param(
        [string]$Html,
        [string]$ArticleClass = "day-desc"
    )
    
    # Find all article tags with the specified class
    $articlePattern = "<article class=`"$ArticleClass`">(.*?)</article>"
    $articleMatches = [regex]::Matches($Html, $articlePattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    
    if ($articleMatches.Count -eq 0) {
        return ""
    }
    
    # Combine all article contents
    $combinedContent = ""
    foreach ($match in $articleMatches) {
        $articleContent = $match.Groups[1].Value
        
        # Preserve <pre><code> blocks - convert them to plain text blocks
        $preCodePattern = "<pre><code>(.*?)</code></pre>"
        $preMatches = [regex]::Matches($articleContent, $preCodePattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
        foreach ($preMatch in $preMatches) {
            $codeContent = $preMatch.Groups[1].Value
            # Decode HTML entities in code blocks
            $codeContent = $codeContent -replace "&lt;", "<" -replace "&gt;", ">" -replace "&amp;", "&" -replace "&quot;", '"' -replace "&#39;", "'"
            # Replace the <pre><code> block with the plain text
            $articleContent = $articleContent -replace [regex]::Escape($preMatch.Value), "`n`n$codeContent`n`n"
        }
        
        # Remove script tags and their content
        $articleContent = [regex]::Replace($articleContent, "<script[^>]*>.*?</script>", "", [System.Text.RegularExpressions.RegexOptions]::Singleline -bor [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        
        # Convert common HTML entities
        $articleContent = $articleContent -replace "&lt;", "<" -replace "&gt;", ">" -replace "&amp;", "&" -replace "&quot;", '"' -replace "&#39;", "'" -replace "&nbsp;", " "
        
        # Convert <p> tags to double newlines
        $articleContent = $articleContent -replace "<p>", "`n`n" -replace "</p>", ""
        
        # Convert <h2> tags to newlines with markers
        $articleContent = $articleContent -replace "<h2[^>]*>", "`n`n" -replace "</h2>", "`n"
        
        # Convert <em> tags to markdown-style emphasis
        $articleContent = $articleContent -replace "<em>", "*" -replace "</em>", "*"
        $articleContent = $articleContent -replace "<code>", "`"" -replace "</code>", "`""
        
        # Remove remaining HTML tags
        $articleContent = [regex]::Replace($articleContent, "<[^>]+>", "")
        
        # Clean up excessive whitespace but preserve intentional line breaks
        $articleContent = $articleContent -replace " +", " "  # Multiple spaces to single space
        $articleContent = $articleContent -replace "`n`n`n+", "`n`n"  # Multiple newlines to double newline
        
        $combinedContent += $articleContent.Trim() + "`n`n"
    }
    
    return $combinedContent.Trim()
}

# Helper function to extract example input from HTML
function Extract-ExampleInput {
    param([string]$Html)
    
    # Look for <pre><code> blocks in the article
    $preCodePattern = "<pre><code>(.*?)</code></pre>"
    $preCodeMatches = [regex]::Matches($Html, $preCodePattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    
    if ($preCodeMatches.Count -gt 0) {
        # Usually the first <pre><code> block contains the example input
        $exampleContent = $preCodeMatches[0].Groups[1].Value
        
        # Decode HTML entities
        $exampleContent = $exampleContent -replace "&lt;", "<" -replace "&gt;", ">" -replace "&amp;", "&" -replace "&quot;", '"' -replace "&#39;", "'"
        
        return $exampleContent.Trim()
    }
    
    return ""
}

# Helper function to split problem into parts
function Split-ProblemIntoParts {
    param([string]$FullHtml)
    
    # Find all article tags
    $articlePattern = "<article class=`"day-desc`">(.*?)</article>"
    $articleMatches = [regex]::Matches($FullHtml, $articlePattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
    
    $part1Content = ""
    $part2Content = ""
    $fullContent = ""
    
    # Process all article tags
    foreach ($articleMatch in $articleMatches) {
        $articleHtml = $articleMatch.Value
        $articleContent = $articleMatch.Groups[1].Value
        
        # Check if this article contains Part Two
        if ($articleContent -match "<h2 id=`"part2`">") {
            # Split into Part 1 and Part 2
            $splitIndex = $articleContent.IndexOf('<h2 id="part2">')
            
            # Part 1: everything before Part Two header
            if (-not $part1Content) {
                $part1Html = "<article class=`"day-desc`">" + $articleContent.Substring(0, $splitIndex) + "</article>"
                $part1Content = Extract-ArticleContent $part1Html
            }
            
            # Part 2: everything from Part Two header onwards
            if (-not $part2Content) {
                $part2Html = "<article class=`"day-desc`">" + $articleContent.Substring($splitIndex) + "</article>"
                $part2Content = Extract-ArticleContent $part2Html
            }
            
            # Extract full content from the complete article
            $fullContent = Extract-ArticleContent $articleHtml
        } else {
            # This is Part 1 only (Part 2 not unlocked yet or in separate article)
            if (-not $part1Content) {
                $part1Content = Extract-ArticleContent $articleHtml
            }
            # If we don't have full content yet, use this article
            if (-not $fullContent) {
                $fullContent = Extract-ArticleContent $articleHtml
            }
        }
    }
    
    # If we have separate Part 1 and Part 2, always combine them for full content
    # This ensures full.txt contains both parts even if extraction missed something
    if ($part1Content -and $part2Content) {
        $fullContent = $part1Content + "`n`n" + $part2Content
    }
    
    # If we didn't find Part 1, try extracting from first article
    if (-not $part1Content -and $articleMatches.Count -gt 0) {
        $part1Content = Extract-ArticleContent $articleMatches[0].Value
        if (-not $fullContent) {
            $fullContent = $part1Content
        }
    }
    
    # If still no content, try extracting the full page
    if (-not $fullContent) {
        $fullContent = Extract-ArticleContent $FullHtml
        if (-not $part1Content) {
            $part1Content = $fullContent
        }
    }
    
    return @{
        Part1 = $part1Content
        Part2 = $part2Content
        Full = $fullContent
    }
}

# Create directory structure
$dayDir = "Inputs\Day$Day"
$notesDir = "Notes\Day$Day"

if (-not (Test-Path $dayDir)) {
    New-Item -ItemType Directory -Path $dayDir -Force | Out-Null
    Write-Host "Created directory: $dayDir" -ForegroundColor Green
}

if (-not (Test-Path $notesDir)) {
    New-Item -ItemType Directory -Path $notesDir -Force | Out-Null
    Write-Host "Created directory: $notesDir" -ForegroundColor Green
}

# Fetch the problem page
Write-Host "Fetching problem page for Day $Day..." -ForegroundColor Cyan
$problemUrl = "https://adventofcode.com/$Year/day/$Day"

# Validate and prepare session cookie
if (-not $SessionCookie -or $SessionCookie.Trim() -eq "") {
    Write-Error "Session cookie is required. Either pass -SessionCookie parameter or set AOC_SESSION environment variable."
    Write-Host "To get your session cookie:" -ForegroundColor Yellow
    Write-Host "  1. Log in to https://adventofcode.com" -ForegroundColor Yellow
    Write-Host "  2. Open browser developer tools (F12)" -ForegroundColor Yellow
    Write-Host "  3. Go to Application/Storage > Cookies > https://adventofcode.com" -ForegroundColor Yellow
    Write-Host "  4. Copy the value of the 'session' cookie" -ForegroundColor Yellow
    Write-Host "  5. Set it: `$env:AOC_SESSION = 'your-cookie-value'" -ForegroundColor Yellow
    exit 1
}

# Clean up the session cookie (remove any 'session=' prefix if present)
$SessionCookie = $SessionCookie.Trim()
if ($SessionCookie -match "^session=(.+)$") {
    $SessionCookie = $matches[1]
}

# Validate cookie format (should be a long alphanumeric string)
if ($SessionCookie.Length -lt 20) {
    Write-Warning "Session cookie appears to be too short. Please verify it's correct."
}

# Create a WebSession with the session cookie for better cookie handling
$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
$sessionCookieObj = New-Object System.Net.Cookie("session", $SessionCookie, "/", "adventofcode.com")
$session.Cookies.Add($sessionCookieObj)

$headers = @{
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
}

try {
    $response = Invoke-WebRequest -Uri $problemUrl -Headers $headers -WebSession $session -UseBasicParsing
    $htmlContent = $response.Content
    
    if ($response.StatusCode -eq 200) {
        Write-Host "Successfully fetched problem page" -ForegroundColor Green
    } else {
        Write-Error "Failed to fetch problem page: HTTP Status $($response.StatusCode)"
        exit 1
    }
} catch {
    $errorMessage = $_.Exception.Message
    Write-Error "Failed to fetch problem page: $errorMessage"
    
    # Provide detailed error information
    if ($_.Exception.Response) {
        try {
            $statusCode = $_.Exception.Response.StatusCode.value__
            Write-Host "  HTTP Status Code: $statusCode" -ForegroundColor Red
            
            # Try to read the response body for more details
            $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
            $responseBody = $reader.ReadToEnd()
            $reader.Close()
            
            if ($responseBody) {
                Write-Host "  Server Response: $responseBody" -ForegroundColor Yellow
            }
            
            # Provide specific guidance based on error codes
            switch ($statusCode) {
                400 {
                    Write-Host "  Error: Bad Request - Authentication required" -ForegroundColor Red
                    Write-Host "  Action: Verify your session cookie is correct and you're logged in." -ForegroundColor Yellow
                }
                401 {
                    Write-Host "  Error: Unauthorized - Invalid or expired session cookie" -ForegroundColor Red
                    Write-Host "  Action: Get a new session cookie from your browser after logging in." -ForegroundColor Yellow
                }
                403 {
                    Write-Host "  Error: Forbidden - Access denied" -ForegroundColor Red
                    Write-Host "  Action: Check that your session cookie is valid." -ForegroundColor Yellow
                }
                404 {
                    Write-Host "  Error: Not Found - Puzzle page not available" -ForegroundColor Red
                    Write-Host "  Possible reasons:" -ForegroundColor Yellow
                    Write-Host "    - The puzzle for Day $Day may not be released yet" -ForegroundColor Yellow
                    Write-Host "    - The day number ($Day) may be incorrect" -ForegroundColor Yellow
                    Write-Host "    - The year ($Year) may be incorrect" -ForegroundColor Yellow
                }
                429 {
                    Write-Host "  Error: Too Many Requests - Rate limited" -ForegroundColor Red
                    Write-Host "  Action: Wait a few moments and try again." -ForegroundColor Yellow
                }
                500 {
                    Write-Host "  Error: Internal Server Error - Server issue" -ForegroundColor Red
                    Write-Host "  Action: Try again in a few moments. If it persists, check adventofcode.com status." -ForegroundColor Yellow
                }
            }
        } catch {
            Write-Warning "  Could not parse error response details: $_"
        }
    } else {
        Write-Host "  Error: No HTTP response received" -ForegroundColor Red
        Write-Host "  Possible reasons:" -ForegroundColor Yellow
        Write-Host "    - Network connectivity issue" -ForegroundColor Yellow
        Write-Host "    - adventofcode.com may be down" -ForegroundColor Yellow
        Write-Host "    - Firewall or proxy blocking the request" -ForegroundColor Yellow
    }
    
    Write-Host "  URL: $problemUrl" -ForegroundColor Gray
    Write-Host "  Tip: Make sure your session cookie is valid and you're logged in to adventofcode.com" -ForegroundColor Cyan
    exit 1
}

# Extract problem content
Write-Host "Parsing problem content..." -ForegroundColor Cyan
$problemParts = Split-ProblemIntoParts $htmlContent
$exampleInput = Extract-ExampleInput $htmlContent

# Fetch the actual input
Write-Host "Fetching puzzle input..." -ForegroundColor Cyan
$inputUrl = "https://adventofcode.com/$Year/day/$Day/input"
$actualInput = ""

try {
    # Use Invoke-WebRequest with the same WebSession for cookie persistence
    $inputResponse = Invoke-WebRequest -Uri $inputUrl -Headers $headers -WebSession $session -UseBasicParsing -ErrorAction Stop
    
    if ($inputResponse.StatusCode -eq 200) {
        # Get the raw content
        $actualInput = $inputResponse.Content
        
        # Remove only trailing whitespace/newlines, preserve content
        $actualInput = $actualInput.TrimEnd()
        
        if ($actualInput.Length -gt 0) {
            Write-Host "Successfully fetched puzzle input" -ForegroundColor Green
        } else {
            Write-Warning "Fetched puzzle input but it appears to be empty after trimming"
            Write-Host "  The server returned a response, but the content was empty or whitespace only." -ForegroundColor Yellow
            Write-Host "  This may indicate the puzzle input is not available yet for Day $Day." -ForegroundColor Yellow
            $actualInput = ""
        }
    } else {
        Write-Warning "Failed to fetch puzzle input: HTTP Status $($inputResponse.StatusCode)"
        Write-Host "  Unexpected status code. Expected 200, received $($inputResponse.StatusCode)" -ForegroundColor Red
        $actualInput = ""
    }
} catch {
    $errorMessage = $_.Exception.Message
    Write-Warning "Failed to fetch puzzle input: $errorMessage"
    
    # Try to get more details from the exception
    if ($_.Exception.Response) {
        try {
            $statusCode = $_.Exception.Response.StatusCode.value__
            Write-Host "  HTTP Status Code: $statusCode" -ForegroundColor Red
            
            # Try to read the response body for more details
            $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
            $responseBody = $reader.ReadToEnd()
            $reader.Close()
            
            if ($responseBody) {
                Write-Host "  Server Response: $responseBody" -ForegroundColor Yellow
            }
            
            # Provide specific guidance based on error codes
            switch ($statusCode) {
                400 {
                    Write-Host "  Error: Bad Request - Authentication required" -ForegroundColor Red
                    Write-Host "  Action: Verify your session cookie is correct and you're logged in." -ForegroundColor Yellow
                }
                401 {
                    Write-Host "  Error: Unauthorized - Invalid or expired session cookie" -ForegroundColor Red
                    Write-Host "  Action: Get a new session cookie from your browser after logging in." -ForegroundColor Yellow
                }
                403 {
                    Write-Host "  Error: Forbidden - Access denied" -ForegroundColor Red
                    Write-Host "  Action: Check that your session cookie is valid and you have access to this puzzle." -ForegroundColor Yellow
                }
                404 {
                    Write-Host "  Error: Not Found - Puzzle input not available" -ForegroundColor Red
                    Write-Host "  Possible reasons:" -ForegroundColor Yellow
                    Write-Host "    - The puzzle for Day $Day may not be released yet" -ForegroundColor Yellow
                    Write-Host "    - The day number ($Day) may be incorrect" -ForegroundColor Yellow
                    Write-Host "    - The year ($Year) may be incorrect" -ForegroundColor Yellow
                }
                429 {
                    Write-Host "  Error: Too Many Requests - Rate limited" -ForegroundColor Red
                    Write-Host "  Action: Wait a few moments and try again." -ForegroundColor Yellow
                }
                500 {
                    Write-Host "  Error: Internal Server Error - Server issue" -ForegroundColor Red
                    Write-Host "  Action: Try again in a few moments. If it persists, check adventofcode.com status." -ForegroundColor Yellow
                }
                default {
                    Write-Host "  Error: Unexpected HTTP status code" -ForegroundColor Red
                }
            }
        } catch {
            Write-Warning "  Could not parse error response details: $_"
        }
    } else {
        Write-Host "  Error: No HTTP response received" -ForegroundColor Red
        Write-Host "  Possible reasons:" -ForegroundColor Yellow
        Write-Host "    - Network connectivity issue" -ForegroundColor Yellow
        Write-Host "    - adventofcode.com may be down" -ForegroundColor Yellow
        Write-Host "    - Firewall or proxy blocking the request" -ForegroundColor Yellow
    }
    
    Write-Host "  URL: $inputUrl" -ForegroundColor Gray
    Write-Host "  Tip: Make sure your session cookie is valid and you're logged in to adventofcode.com" -ForegroundColor Cyan
    $actualInput = ""
}

# Write files
Write-Host "Writing files..." -ForegroundColor Cyan

# Write input files
$fullInputPath = Join-Path $dayDir "input.txt"

if ($actualInput -and $actualInput.Length -gt 0) {
    # Write the input content - preserve line breaks
    [System.IO.File]::WriteAllText($fullInputPath, $actualInput, [System.Text.Encoding]::UTF8)
    Write-Host "  Created: $dayDir\input.txt" -ForegroundColor Green
} else {
    [System.IO.File]::WriteAllText($fullInputPath, "", [System.Text.Encoding]::UTF8)
    Write-Warning "  Created: $dayDir\input.txt (EMPTY - puzzle input was not fetched)"
    Write-Host "  To manually fetch:" -ForegroundColor Yellow
    Write-Host "    1. Log in to https://adventofcode.com/$Year/day/$Day" -ForegroundColor Yellow
    Write-Host "    2. Click 'get your puzzle input' link" -ForegroundColor Yellow
    Write-Host "    3. Copy the content and paste it into $dayDir\input.txt" -ForegroundColor Yellow
    Write-Host "  Or check the error messages above for troubleshooting steps." -ForegroundColor Yellow
}

if ($exampleInput -and $exampleInput.Length -gt 0) {
    $exampleInput | Out-File -FilePath "$dayDir\example.txt" -Encoding utf8 -NoNewline
    Write-Host "  Created: $dayDir\example.txt" -ForegroundColor Green
} else {
    "" | Out-File -FilePath "$dayDir\example.txt" -Encoding utf8
    Write-Warning "  Created: $dayDir\example.txt (EMPTY - example input not found in problem description)"
    Write-Host "  You may need to manually extract the example from the problem description." -ForegroundColor Yellow
}

# Write note files
# Always write full.txt, input.txt, and example.txt
if ($problemParts.Full -and $problemParts.Full.Length -gt 0) {
    $problemParts.Full | Out-File -FilePath "$notesDir\full.txt" -Encoding utf8
    Write-Host "  Created: $notesDir\full.txt" -ForegroundColor Green
} else {
    "" | Out-File -FilePath "$notesDir\full.txt" -Encoding utf8
    Write-Warning "  Created: $notesDir\full.txt (EMPTY - problem description not parsed correctly)"
    Write-Host "  The problem page may have a different structure than expected." -ForegroundColor Yellow
}

# Write part-specific files based on Part parameter
# If Part is not specified, write both parts. Otherwise, only write the specified part.
$fetchPart1 = -not $PSBoundParameters.ContainsKey('Part') -or $Part -eq 1
$fetchPart2 = -not $PSBoundParameters.ContainsKey('Part') -or $Part -eq 2

if ($fetchPart1) {
    if ($problemParts.Part1 -and $problemParts.Part1.Length -gt 0) {
        $problemParts.Part1 | Out-File -FilePath "$notesDir\part1.txt" -Encoding utf8
        Write-Host "  Created: $notesDir\part1.txt" -ForegroundColor Green
    } else {
        "" | Out-File -FilePath "$notesDir\part1.txt" -Encoding utf8
        Write-Warning "  Created: $notesDir\part1.txt (EMPTY - Part 1 description not found)"
        if ($problemParts.Part2) {
            Write-Host "  Note: Part 2 was found, but Part 1 may not be available yet or parsing failed." -ForegroundColor Yellow
        }
    }
}

if ($fetchPart2) {
    if ($problemParts.Part2 -and $problemParts.Part2.Length -gt 0) {
        $problemParts.Part2 | Out-File -FilePath "$notesDir\part2.txt" -Encoding utf8
        Write-Host "  Created: $notesDir\part2.txt" -ForegroundColor Green
    } else {
        "" | Out-File -FilePath "$notesDir\part2.txt" -Encoding utf8
        Write-Warning "  Created: $notesDir\part2.txt (EMPTY - Part 2 not unlocked yet or not found)"
        Write-Host "  Part 2 is typically unlocked after completing Part 1." -ForegroundColor Yellow
    }
}

# Summary message
if (-not $PSBoundParameters.ContainsKey('Part')) {
    Write-Host "`nDone! Files created for Day $Day (all parts)" -ForegroundColor Green
} else {
    Write-Host "`nDone! Files created for Day $Day, Part $Part" -ForegroundColor Green
}
Write-Host "`nNote: You can set the AOC_SESSION environment variable to avoid passing -SessionCookie each time." -ForegroundColor Cyan

