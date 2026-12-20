$ErrorActionPreference = "Stop"

$RepositoryRoot = Split-Path -Parent $PSScriptRoot
$ImageName = "wow-combat-tracker-tests:lua5.1"

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw "Docker is required to run the tests."
}

$PreviousErrorActionPreference = $ErrorActionPreference
$ErrorActionPreference = "Continue"
docker version *> $null
$DockerExitCode = $LASTEXITCODE
$ErrorActionPreference = $PreviousErrorActionPreference

if ($DockerExitCode -ne 0) {
    throw "Docker is installed but the daemon is not available. Start Docker Desktop and try again."
}

docker build --file (Join-Path $RepositoryRoot "Dockerfile") --tag $ImageName $RepositoryRoot
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

docker run --rm $ImageName
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
