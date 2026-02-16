using Pkg.Artifacts

lib_path = joinpath(artifact"HV", "libmoocore.so")

function fpli_hv_exemple()

    D = [1.0 9.0; 3.0 8.0; 4.0 6.0; 7.0 4.0; 9.0 1.0]
    
    n = 5
    d = 2

    ref = [10.0, 10.0]

    #@show D
    #@show ref

    # Julia is row-major while C is column-major, so we neeed to permute the dimensions of the matrix
    Dt = permutedims(D) # LinearAlgebra.transpose does not work as it's a lazy operation, so the underlying data (sent as a pointer array to C) is still row-major

    #@show Dt

    res = @ccall lib_path.fpli_hv(  Dt::Ptr{Cdouble}, 
                                      n::Csize_t, 
                                      d::Csize_t, 
                                      ref::Ptr{Cdouble}
                                   )::Cdouble

    #@show res

    #@show typeof(res)

    return res

    
end

function fpli_hv(data_points::Matrix{Float64}, n::Int, d::Int, ref::Vector{Float64}, verbose=false)
    D = copy(data_points)
    r = ref
    
    if verbose
        @show D
        @show r
    end
    

    # Julia is row-major while C is column-major, so we need to permute the dimensions of the matrix
    Dt = permutedims(D) # LinearAlgebra.transpose does not work as it's a lazy operation, so the underlying data (sent as a pointer array to C) is still row-major

    if verbose
        @show Dt
    end

    res = @ccall lib_path.fpli_hv(  Dt::Ptr{Cdouble}, 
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


# computes the hypervolume for given data points and given reference point, in minimization
# dimension of ref must be equal to column dimension of data_points matrix
function _hv(data_points::Matrix{Float64}, ref::Vector{Float64}, verbose=false)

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

    res = @ccall lib_path.fpli_hv(  Dt::Ptr{Cdouble}, 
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

function hv(data_points::Matrix{Float64}, ref::Vector{Float64}, maximize=false)
    D = copy(data_points)
    r = ref
    if maximize == true
        D[:,:] = -D[:,:]
    end
    
    return _hv(D, r)
end

function hv(data_points::Matrix{Float64}, ref::Vector{Float64}, maximizes::Vector{Bool})
    D = copy(data_points)
    r = ref
    for imax in 1:(size(maximizes, 1))
        if maximizes[imax]
            D[:, imax] = -D[:, imax]
        end
    end
    
    return _hv(D, r)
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

function _hv(data_points::Matrix{Float64})
    D = copy(data_points)

    r = generate_ref(D)
    
    return _hv(D, r)
end

function hv(data_points::Matrix{Float64}, maximize=false)
    D = copy(data_points)

    if maximize == true
        D[:,:] = -D[:,:]
    end
    
    return _hv(D)
end

function hv(data_points::Matrix{Float64}, maximizes::Vector{Bool})
    D = copy(data_points)
    
    d = size(D, 2)

    for imax in 1:d
        if maximizes[imax]
            D[:, imax] = -D[:, imax]
        end
    end

    return _hv(D)
end

# TODO : add hv_file style methods, reading from the testsuite formats in https://github.com/multi-objective/testsuite 
# for this, use read_datasets() or read_double_data() methods in io.c (so through ccall to lib_path)
# TODO : get some test files to use hv_file() on
