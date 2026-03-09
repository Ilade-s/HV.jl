# modified from https://pkgdocs.julialang.org/v1/artifacts/#Using-Artifacts
repository_adress = "https://github.com/multi-objective/moocore.git"

const libext     = Sys.iswindows() ? ".dll" : Sys.isapple() ? ".dylib" : ".so"
const libwithext = "libmoocore" * libext

println("Compiling MOOCORE as Artifact...")

@show LOAD_PATH
push!(LOAD_PATH, "@Pkg")
@show LOAD_PATH

using Pkg.Artifacts

# This is the path to the Artifacts.toml we will manipulate
artifact_toml = joinpath("../", "Artifacts.toml")

# Query the `Artifacts.toml` file for the hash bound to the name "HV"
# (returns `nothing` if no such binding exists)
HV_hash = artifact_hash("HV", artifact_toml)

if !isnothing(HV_hash) # if the artifact already exists, then remove the old lib to compile the possible changes
    remove_artifact(HV_hash)
end
# create_artifact() returns the content-hash of the artifact directory once we're finished creating it
HV_hash = create_artifact() do artifact_dir
    # compilation with gcc as shared lib (-shared flag), with non-positional code (-fpic flag)
    run(`git clone "$(repository_adress)" "repo/"`)
    cd("repo/c")
    run(`make shlibs`)
    mv(libwithext, joinpath(artifact_dir, libwithext))
    # retirer source inutile après make ?
    cd("../..")
    rm("repo/", recursive=true)
end

# Now bind that hash within our `Artifacts.toml`.  `force = true` means that if it already exists,
# just overwrite with the new content-hash.
bind_artifact!(artifact_toml, "HV", HV_hash, force = true)

# Get the path to the HV libary
# this should be something like `~/.julia/artifacts/{uuid}` -> library is a HV.so file in this folder
HV_path = artifact_path(HV_hash)

println("Libary successfully compiled as artifact !")