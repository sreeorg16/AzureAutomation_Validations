# Read the JSON file
$jsonFile = "RepoDetails.json"
$jsonContent = Get-Content -Path $jsonFile -Raw | ConvertFrom-Json


# Define the branches you want to fetch, excluding 'main' since it's already cloned
$branches = @("develop")

# Loop through each repository entry in the JSON file
foreach ($repo in $jsonContent.repositories) {
    $sourceUrl = $repo.sourceUrl
    $targetUrl = $repo.targetUrl

    Write-Output "Processing source repo: $sourceUrl"
    Write-Output "Target repo: $targetUrl"

    # Extract repo name from source URL
    $repoName = ($sourceUrl -split '/_git/')[1]
    # Clone the main branch from the source repository using PAT
    $sourceUrlWithToken = $sourceUrl -replace "https://", "https://$env:Source_PATToken@"
    git clone --branch main --single-branch $sourceUrlWithToken
    Set-Location -Path $repoName

    # Add the target repository as a remote using PAT
    $targetUrlWithToken = $targetUrl -replace "https://", "https://$env:Target_PATToken@"
    git remote add target $targetUrlWithToken

    # Push the main branch to the target repository
    git push target main

    
# Fetch and push the specified branches
   #foreach ($branch in $branches) {
    #git fetch origin ${branch}:${branch}
    #git push target $branch
    #}
    

    # Clean up
    Set-Location -Path ..
    Remove-Item -Recurse -Force $repoName

    Write-Output "Completed processing for $sourceUrl"
}
