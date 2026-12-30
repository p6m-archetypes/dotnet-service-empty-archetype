--- Render-verification suite for the .NET "empty" archetype: the overlay lays down the platform
--- layer and nothing else, leaves no template marker behind, and its manifests and workflows parse.
---
--- Each test covers a claim in docs/design/rendering.md; `prova attest` holds every claim to a proof
--- that ran, and `prova specs backfill` holds every proof here to a claim. The overlay standards
--- (E1–E7) themselves are the `prova-p6m-standards` package's claims, held by proofs/overlay.prova.lua.
--- Nothing here builds or boots (E7).

local p6m = require("p6m")

local DOC = "docs/design/rendering.md#"

-- The two protocols an overlay renders for: the hollow REST retrofit, and gRPC with resources.
local VARIANTS = {
  { application = "Example Service", protocol = "REST" },
  { application = "Billing", protocol = "gRPC", persistence = "PostgreSQL", cache = "Redis",
    messaging = "Kafka", messaging_access = "consume" },
}

-- The PascalCase name a greenfield .NET render would give the application's solution and project.
local function pascal(name)
  return (name:gsub("(%w)(%w*)", function(a, b) return a:upper() .. b end):gsub("%W", ""))
end

for _, v in ipairs(VARIANTS) do
  local overlay = p6m.empty.spec{
    language = "dotnet", application = v.application, solution = "acme-platform",
    registry = "ghcr.io/acme", protocol = v.protocol, persistence = v.persistence,
    cache = v.cache, messaging = v.messaging, messaging_access = v.messaging_access,
  }
  local P = pascal(v.application)

  archetect.verify(p6m.empty.render(overlay), {
    name = overlay.label .. ":platform-layer",
    expected_files = {
      ".dockerignore",
      ".platform/docker/local/Dockerfile",
      ".platform/docker/prd/Dockerfile",
      ".github/workflows/build.yaml",
    },
    -- A retrofit lands on an existing application: it must not write the application's files.
    absent_files = {
      P .. ".sln",
      P .. "/" .. P .. ".csproj",
      P .. "/Program.cs",
      "Program.cs",
      "Directory.Build.props",
      "README.md",
      "Dockerfile",
    },
    yaml_globs = { ".platform/kubernetes/**/*.yaml", ".github/workflows/*.yaml" },
    covers = {
      layout = DOC .. "platform-layer-only",
      fully_rendered = DOC .. "fully-rendered",
      yaml = DOC .. "manifests-parse",
    },
  })
end
