using HV
using Test

D = [1.0 9.0; 3.0 8.0; 4.0 6.0; 7.0 4.0; 9.0 1.0]
    
n = 5
d = 2

ref = [10.0, 10.0]

#@show typeof(D)
#@show typeof(ref)

@testset "HV.jl" begin
    @test HV.fpli_hv_exemple() == 37.0
    @test HV.fpli_hv(D, n, d, ref) == 37.0
end
