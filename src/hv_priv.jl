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

"""Hypervolume indicator. (_hypervolume)

Compute the hypervolume metric with respect to a given reference point
assuming minimization of all objectives.

Parameters
----------
pts :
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
function _hypervolume( pts :: Matrix{Float64}, ref :: Vector{Float64} ) :: Float64 
    # computes the hypervolume for given data points and given reference point, in minimization
    # dimension of ref must be equal to column dimension of data_points matrix
    # --- Preconditions 
    @assert size(pts,2) ≥ 2 "input data must have at least 2 columns"
    @assert size(pts,2) == length(ref) "data and reference need to have the same number of objectives"
    
    # --- Converting (without copy) from column-major Julia to row-major C
    c_pts = permutedims(pts)

    # --- Converting Julia types to C types
    c_n, c_d  = Csize_t.( size(pts) )    
    c_ref     = Cdouble.(ref) 

    # --- Calling the C shared library
    result = GC.@preserve c_pts c_ref  begin
        @ccall libmoocore.fpli_hv(
            c_pts :: Ptr{Cdouble},   # points
            c_n   :: Csize_t,        # number of points
            c_d   :: Csize_t,        # number of objectives
            c_ref :: Ptr{Cdouble}    # reference
        )::Cdouble
    end

    # --- Converting C types to Julia types
    return Float64(result)
end


"""read_dataset

reads data file that reads n points in dim dimensions (ignoring empty lines and spaces) and return an n x dim Matrix of Float64. 
(see input1.dat for exemple)

Parameters
----------
fname :
    filename of the dataset to read
Returns
-------
    n x dim Matrix of type Float64

"""
function read_dataset(fname::String)::Matrix{Float64}
    data = Float64[]
    dim = 0
    n = 0

    for line in eachline(fname)
        line = strip(line)
        isempty(line) && continue

        vals = parse.(Float64, split(line))
        dim == 0 && (dim = length(vals))

        append!(data, vals)
        n += 1
    end

    return reshape(data, dim, n)'   # n × dim
end

"""generate_ref

generates a valid reference point by adding a 1/10th of the spread of values in each dimension to the minimum in each dimension

Parameters
----------
dpmin :
    Matrix of type Float64 (data points) in minimisation
Returns
-------
    valid reference point to use in hypervolume() (Vector of Float64)

"""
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

"""generate_ref2

generates a valid reference point by adding 1 to the minimum in each dimension

Parameters
----------
dpmin :
    Matrix of type Float64 (data points) in minimisation
Returns
-------
    valid reference point to use in hypervolume() (Vector of Float64)
    
"""
function generate_ref2(dpmin::Matrix{Float64})
    return vec( maximum(dpmin, dims=1) .+ 1.0 )
end

"""Hypervolume indicator. (hypervolume)

Main method, computes the hypervolume metric, allowing to choose the reference point to use and the direction of optimization per dimension
Giving pts and a ref has the same behaviour as the _hypervolume method

Parameters
----------
pts :
    either 2D matrix of numerical values, where each row gives the coordinates of a point,
    or filname of a dataset containing the data points (format of input1.dat)
ref :
    Reference point as a 1D vector or nothing. Must be same length as a single point in the ``pts``.
    if it is missing or nothing, it is computed by generate_ref2 on the data points
max :
    Boolean, 1D vector of Boolean or nothing. 1D vector Must be same length as a single point in the ``pts``
    indicates direction of optimization : 
        if true then maximization on all dimensions ;
        if false or nothing then minimization on all dimensions ; 
        if 1D vector of Bool, then max (true) or min (false) for each dimension in order ;

Returns
-------
    A single numerical value, the hypervolume indicator.

Example
-------
dat = [ 5 5 ; 4 6 ; 2 7 ; 7 4 ]
hypervolume(dat, ref=[10, 10])
38.0

"""
function hypervolume(  pts :: Union{Matrix{<:Real}, String} ;
                        ref :: Union{Vector{<:Real}, Nothing} = nothing ,
                        max :: Union{Nothing, Bool, Vector{Bool}} = nothing
                    )

    if pts isa String
        D = read_dataset(pts)
    else
        D = copy(pts)
    end
                    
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

    return _hypervolume(D, r)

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
      Status `/tmp/jl_CbJ5Wl/Project.toml`
    (dependencies...)
        Info Packages marked with ⌅ have new versions available but compatibility constraints restrict them from upgrading.
Precompiling for configuration --code-coverage=none --color=yes --check-bounds=yes --warn-overwrite=yes --depwarn=yes --inline=yes --startup-file=no --track-allocation=none
Precompiling packages finished.
  1 dependency successfully precompiled in 2 seconds. 116 already precompiled.
  1 dependency had output during precompilation:
┌ HV
│  extension according the OS : .so
│  path                       : /home/rafi4/.julia/artifacts/dc9249dda17e347cb2f47587426fe83b43fb7d24/libmoocore.so
└  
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
 
opt non fourni : minimisation 
ref fourni 
D = [8.075596533325871 2.407025535604223; 8.660944458216182 3.640501439918415; 0.20816431319298268 4.6227546908596; 4.881432799420187 9.094731372977776; 0.22997366985771173 1.11772205048885; 1.516436358882681 3.079337313149435; 6.081528410951497 4.587438533417284; 2.3530968030921873 0.79055172368896; 8.747545403381238 1.715758619635774; 0.587994749876203 0.738911812540355; 8.588487717331967 3.697813130763315; 1.5964887994915449 5.98825094023213; 5.281236703887404 3.478009688558058; 2.1631595210668535 4.73944349565763; 9.579301384819974 5.792432363411047; 2.858913413972806 4.49240941089634; 0.9746867640001433 7.65893643549851; 6.476482371060755 2.812416196675602; 5.8451856377290525 6.09190964383117; 0.5317308719460216 9.73244829021451; 6.5282821401903135 4.62977769600222; 8.440251145602728 6.678219699307396; 8.685017638265858 3.307870627999741; 8.918113357333493 3.3898036403674174; 2.607641181852119 6.313098518029577; 6.142351394610561 8.84959278039159; 3.2250970865541824 6.152283396875086; 0.37731544764882763 9.022117521700476; 4.721204168412649 6.374719127366487; 4.610239315209966 2.2923199798311846; 9.975144295633106 3.41528862187762; 7.07633621832969 4.443854831157684; 1.5450725701160426 2.7181472478127446; 3.0076613874076075 4.637098756802058; 3.4097651220298753 2.1136231027924506; 4.082948779275862 7.695859178096489; 0.2901393023412995 8.322594122652166; 6.323241427627681 1.2814098921502688; 7.74140672115409 5.0006638859516634; 1.5450625501794417 0.3830312233262651; 8.113182843747358 6.455815967150459; 4.434984522658629 4.131506480016162; 7.8685163591333005 3.173343470907662; 8.686991427474887 5.31298269821866; 8.758337308445093 8.988868850362223; 9.78758588762432 1.412382765594492; 7.853441420989912 3.022190539811786; 0.901706796640461 7.493769462486671; 0.1747055597195173 8.890663430988917; 6.163150300484419 7.938401212563833; 4.104768524680931 9.67891782194583; 8.579118682450876 0.3516975239156062; 4.9652583719732375 1.9435330516410203; 8.17231096446568 9.76977853097948; 6.784984926701287 0.5638079644445866; 2.718912135243628 6.943274809465108; 3.41869650212319 9.384374667642259; 6.454319548281916 4.060443879503395; 1.1309630636314307 9.726454362756686; 8.34008115019884 5.7069891876906595; 9.301370427932444 2.1432853237244425; 9.695319492357159 7.222125228650899; 2.0113940991604218 9.387384421945862; 4.0895251515646285 8.269917273689007; 5.193575918195671 9.430837249658266; 9.306081015187335 7.694332464305762; 3.3403539670375997 2.8937744445502; 4.535908200774786 8.130269484124215; 0.9900878375955129 8.846919229882026; 9.73980549839088 0.3668870724311291; 9.730578754907608 6.158475618578601; 7.344009007535411 6.392053417149471; 1.0685570659857606 6.710242902664557; 7.925112948747145 3.926695979357853; 4.186464357058625 8.770482820044384; 1.4480632458110483 9.671189869200102; 4.936638226752783 6.209570742063123; 2.1505417539739375 9.201280366129065; 2.6234983942176906 7.207017342503452; 5.939875435454276 8.401363142382209; 4.3510208123598755 3.9462134812484457; 0.792935737907638 6.466054136449483; 1.5849888627033186 2.87955366508796; 9.943327133705218 1.5018650337708788; 3.3093051385505365 9.8833340552713; 7.046944669377279 1.8348435769055174; 5.490272289337653 7.19727918809449; 0.6510164008245374 9.423812130809221; 1.3029144856969155 4.504176981643322; 4.810156892044506 8.914324447504328; 0.6223027131455723 3.5694532411916597; 1.3913956384270905 2.8479460274795794; 6.830412903586499 9.231469826582234; 0.8672396507619968 1.5859908886337062; 6.431355372602436 1.001535692380639; 6.828978930106149 5.770930022029421; 4.925997256924397 2.704925186572345; 1.2223439449845679 5.689503107508518; 7.994669587594613 2.8112253708907464; 2.127002885257127 2.43114173891515]
r = [10.0, 10.0]
 
Test Summary: | Pass  Total  Time
HV.jl         |    7      7  1.6s
     Testing HV tests passed 
 =#