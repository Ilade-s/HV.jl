using Pkg.Artifacts

ROW_NUMBER = 5 # rows number (number of solutions)
COLUMN_NUMBER = 2 # column number (number of dimensions)

lib_path = joinpath(artifact"HV", "libmoocore.so")

function fpli_hv_exemple()

    n = ROW_NUMBER
    d = COLUMN_NUMBER

    D = [1.0 9.0; 3.0 8.0; 4.0 6.0; 7.0 4.0; 9.0 1.0]
    
    n = 5
    d = 2

    ref = [10.0, 10.0]

    @show D
    @show ref

    # Julia is row-major while C is column-major, so we neeed to permute the dimensions of the matrix
    Dt = permutedims(D) # LinearAlgebra.transpose does not work as it's a lazy operation, so the underlying data (sent as a pointer array to C) is still row-major

    @show Dt

    res = @ccall lib_path.fpli_hv(  Dt::Ptr{Cdouble}, 
                                      n::Csize_t, 
                                      d::Csize_t, 
                                      ref::Ptr{Cdouble}
                                   )::Cdouble

    @show res

    @show typeof(res)

    return res

    
end

function fpli_hv(D::Matrix{Float64}, n::Int, d::Int, ref::Vector{Float64})

    @show D
    @show ref

    # Julia is row-major while C is column-major, so we neeed to permute the dimensions of the matrix
    Dt = permutedims(D) # LinearAlgebra.transpose does not work as it's a lazy operation, so the underlying data (sent as a pointer array to C) is still row-major

    @show Dt

    res = @ccall lib_path.fpli_hv(  Dt::Ptr{Cdouble}, 
                                      n::Csize_t, 
                                      d::Csize_t, 
                                      ref::Ptr{Cdouble}
                                   )::Cdouble

    @show res

    @show typeof(res)

    return res
    
end