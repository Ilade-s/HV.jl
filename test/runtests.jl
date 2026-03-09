using HV
using Test

pts = [ 5.0 5 ; 
        4 6 ; 
        2 7 ; 
        7 4  ]
fname = "data/input1.dat"

        
@testset "HV.jl" begin
    @test HV.hypervolume(pts) == 14.0
    @test HV.hypervolume(pts, ref=[ 10.0, 10.0 ]) == 38.0
    @test HV.hypervolume(pts, max=true) == 14.0
    @test HV.hypervolume(pts, max=[true,false]) == 24.0
    @test HV.hypervolume(pts, ref=[ 0.0, 0.0 ], max=true) == 39.0
    @test HV.hypervolume(pts, ref=[ 0.0, 10.0 ], max=[true,false]) == 42.0
    dataset = HV.read_dataset(fname)
    @test HV.hypervolume(dataset, ref=[ 10.0, 10 ]) ≈ 93.55 atol=0.01
    @test HV.hypervolume(fname, ref=[ 10.0, 10 ]) ≈ 93.55 atol=0.01
end

