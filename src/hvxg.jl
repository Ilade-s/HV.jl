# ==============================================================================
# ==============================================================================
using Pkg.Artifacts


# — Setting the absolute path on the folder containing the Julia program
const libext     = Sys.iswindows() ? ".dll" : Sys.isapple() ? ".dylib" : ".so"
const libmoocore = joinpath(artifact"HV", "libmoocore" * libext)

println("extension according the OS : ", libext)
println("path                       : ", libmoocore)


# ==============================================================================
# ==============================================================================

"""Hypervolume indicator.

Compute the hypervolume metric with respect to a given reference point
assuming minimization of all objectives.

Parameters
----------
data :
    2D matrix of numerical values, where each row gives the coordinates of a point.
ref :
    Reference point as a 1D vector. Must be same length as a single point in the ``data``.

Returns
-------
    A single numerical value, the hypervolume indicator.

Example
-------
dat = [ 5 5 ; 4 6 ; 2 7 ; 7 4 ]
hypervolume(dat, ref=[10, 10])
38.0

"""

# computes the hypervolume for given data points and given reference point, in minimization
# dimension of ref must be equal to column dimension of data_points matrix
function _hv(data_points::Matrix{<:Real}, ref::Vector{<:Real}, verbose=false)

    D = copy(data_points)
    r = ref

    if verbose
        @show D
        @show r
    end

    n, d = size(D)

    # Julia is row-major while C is column-major, so we need to permute the dimensions of the matrix
    Dt = permutedims(D) # LinearAlgebra.transpose does not work as it's a lazy operation, so the underlying data (sent as a pointer array to C) is still row-major

    if verbose
        @show Dt
    end

    res = @ccall libmoocore.fpli_hv(  Dt::Ptr{Cdouble}, 
                                      n::Csize_t, 
                                      d::Cuint, 
                                      r::Ptr{Cdouble}
                                   )::Cdouble

    
    if verbose
        @show res
        @show typeof(res)
    end
    

    return res
    
end

function generate_ref(dpmin::Matrix{Float64}) # could compute max and mins itself, like in cmdline.h, but would use more memory that way ?
    D = copy(dpmin)
    _, d = size(D)
    ref = fill(0.0, d)
    for c in 1:d
        maxd = maximum(D[:,c])
        ref[c] = maxd + 0.1 * (maxd - minimum(D[:,c]))
    end

    return ref
end

function generate_ref2(dpmin::Matrix{Float64})
    return vec( maximum(dpmin, dims=1) .+ 1.0 )
end

function hypervolume(  pts :: Matrix{<:Real} ;
                        ref :: Union{Vector{<:Real}, Nothing} = nothing ,
                        max :: Union{Nothing, Bool, Vector{Bool}} = nothing
                    )

    D = copy(pts)
                    
    if max === nothing
        println("opt non fourni : minimisation ")
    elseif max isa Bool
        println("opt est un booléen : ", max)
        if max == true
            D[:,:] = -D[:,:]
    end
    elseif max isa Vector{Bool}
        println("opt est un vecteur de booléens : ", max)
        d = size(D, 2)

        for imax in 1:d
            if max[imax]
                D[:, imax] = -D[:, imax]
            end
        end
    end

    if ref === nothing
        println("ref non fourni ")
        #r = generate_ref(D)
        r = generate_ref2(D)
    else
        println("ref fourni ")
        r = ref
    end

    @show D
    @show r

    println(" ")

    return _hv(D, r)

end



#= dump 


rafi4@MSI:/mnt/c/Users/rafi4/Documents/Code/HV.jl$ julia
        Info The latest version of Julia in the `release` channel is 1.12.5+0.x64.linux.gnu. You currently have `1.12.4+0.x64.linux.gnu` installed. Run:

  juliaup update

in your terminal shell to install Julia 1.12.5+0.x64.linux.gnu and update the `release` channel to that version.
               _
   _       _ _(_)_     |  Documentation: https://docs.julialang.org
  (_)     | (_) (_)    |
   _ _   _| |_  __ _   |  Type "?" for help, "]?" for Pkg help.
  | | | | | | |/ _` |  |
  | | |_| | | | (_| |  |  Version 1.12.4 (2026-01-06)
 _/ |\__'_|_|_|\__'_|  |  Official https://julialang.org release
|__/                   |

(@v1.12) pkg> activate .
  Activating project at `/mnt/c/Users/rafi4/Documents/Code/HV.jl`

(HV) pkg> test
     Testing HV
      Status `/tmp/jl_IjCEL2/Project.toml`
  [12aac903] BinaryBuilder v0.6.6
  [9a99d528] HV v1.0.0-DEV `/mnt/c/Users/rafi4/Documents/Code/HV.jl`
  [44cfe95a] Pkg v1.12.1
  [8dfed614] Test v1.11.0
      Status `/tmp/jl_IjCEL2/Manifest.toml`
  ... (cut due to number of dependencies of those packages)
        Info Packages marked with ⌅ have new versions available but compatibility constraints restrict them from upgrading.
     Testing Running tests...
opt non fourni : minimisation 
ref non fourni 
D = [5.0 5.0; 4.0 6.0; 2.0 7.0; 7.0 4.0]
r = [8.0, 8.0]
 
opt non fourni : minimisation 
ref fourni 
D = [5.0 5.0; 4.0 6.0; 2.0 7.0; 7.0 4.0]
r = [10.0, 10.0]
 
opt est un booléen : true
ref non fourni 
D = [-5.0 -5.0; -4.0 -6.0; -2.0 -7.0; -7.0 -4.0]
r = [-1.0, -3.0]
 
opt est un vecteur de booléens : Bool[1, 0]
ref non fourni 
D = [-5.0 5.0; -4.0 6.0; -2.0 7.0; -7.0 4.0]
r = [-1.0, 8.0]
 
opt est un booléen : true
ref fourni 
D = [-5.0 -5.0; -4.0 -6.0; -2.0 -7.0; -7.0 -4.0]
r = [0.0, 0.0]
 
opt est un vecteur de booléens : Bool[1, 0]
ref fourni 
D = [-5.0 5.0; -4.0 6.0; -2.0 7.0; -7.0 4.0]
r = [0.0, 10.0]
 
Test Summary: | Pass  Total  Time
HV.jl         |    6      6  1.3s
     Testing HV tests passed 
 =#