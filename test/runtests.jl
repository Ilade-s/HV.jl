using HV
using Test

@testset "HV.jl" begin
    @test HV.fpli_hv_exemple() == 37.0
end
