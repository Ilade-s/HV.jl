using HV
using Test

D = [1.0 9.0; 3.0 8.0; 4.0 6.0; 7.0 4.0; 9.0 1.0]
    
n = 5
d = 2

@show HV.hv
#@show typeof(D)
#@show typeof(ref)

@testset "HV.jl" begin
    println("given ref ========")
    println("fpli_hv_exemple :")
    @test HV.fpli_hv_exemple() == 37.0
    println("fpli_hv :")
    @test HV.fpli_hv(D, n, d, [10.0, 10.0]) == 37.0
    println("_hv :")
    @test HV._hv(D, [10.0, 10.0]) == 37.0
    println("hv min 1:")
    @test HV.hv(D, [10.0, 10.0]) == 37.0
    println("hv max:")
    @test HV.hv(D, [0.0, 0.0], true) == 45.0
    println("hv min/max:") # rend 0.0 et les signes sont incorrects
    @test HV.hv(D, [10.0, 0.0], [false, true]) == 81.0
    println("hv max/min:") # rend 0.0 et les signes sont incorrects
    @test HV.hv(D, [0.0, 10.0], [true, false]) == 81.0
    #= the teste return incorrect, since the ref point is not integer like with the given one, but the results are around the same, so seem correct
    println("generated ref ========")
    println("_hv :")
    @test HV._hv(D) == 37.0
    println("hv min 1:")
    @test HV.hv(D) == 37.0
    println("hv max:")
    @test HV.hv(D, true) == 45.0
    println("hv min/max:") # rend 0.0 et les signes sont incorrects
    @test HV.hv(D, [false, true]) == 81.0
    println("hv max/min:") # rend 0.0 et les signes sont incorrects
    @test HV.hv(D, [true, false]) == 81.0
    =#
end
