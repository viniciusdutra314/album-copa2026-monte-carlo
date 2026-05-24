const NUM_FIGURINHAS = 980
const FIGURINHAS_POR_PACOTE = 7
const PREÇO_POR_PACOTE = 7
const NUM_SIMULAÇÕES = 100_000
using CairoMakie
using Printf
using StatsBase

function simular_álbum(NUM_FIGURINHAS::Int, FIGURINHAS_POR_PACOTE::Int)::Int
    album = Set{Int}()
    pacotes_comprados = 0
    while length(album) < NUM_FIGURINHAS
        pacote = sample(1:NUM_FIGURINHAS, FIGURINHAS_POR_PACOTE, replace=false)
        for figurinha in pacote
            push!(album, figurinha)
        end
        pacotes_comprados += 1
    end
    return pacotes_comprados
end

function plot()
    num_pacotes_comprados = Vector{Int}(undef, NUM_SIMULAÇÕES)
    Threads.@threads for i in 1:NUM_SIMULAÇÕES
        num_pacotes_comprados[i] = simular_álbum(NUM_FIGURINHAS, FIGURINHAS_POR_PACOTE)
    end
    dinheiro_gasto = num_pacotes_comprados .* PREÇO_POR_PACOTE
    figure = Figure(size=(1200, 500))
    title = @sprintf "Simulação de Monte Carlo (%d álbuns) - Álbum de Figurinhas" NUM_SIMULAÇÕES
    ax = Axis(figure[1, 1],
        title=title,
        xlabel="Dinheiro gasto (R\$)",
        ylabel="Ocorrências",
        xgridvisible=true,
        xticks=0:2000:maximum(dinheiro_gasto),
        xtickformat=values -> ["R\$ $(Int(v))" for v in values],
    )
    hist!(ax, dinheiro_gasto, bins=100)

    sort!(dinheiro_gasto)
    cumulative = ecdf(dinheiro_gasto)

    ytick_values = [1.0, 1e-1, 1e-2, 1e-3, 1e-4, 1e-5]
    ytick_values = filter(v -> v >= minimum(1 .- cumulative.(dinheiro_gasto)) && v <= maximum(1 .- cumulative.(dinheiro_gasto)), ytick_values)

    ax2 = Axis(figure[1, 2],
        title="Função de Sobrevivência (Survival Function)",
        xlabel="Dinheiro gasto (R\$)",
        ylabel="Probabilidade de Ainda Não Completar",
        xgridvisible=true,
        ygridvisible=true,
        ygridcolor=:gray,
        xticks=0:2000:maximum(dinheiro_gasto),
        xtickformat=values -> ["R\$ $(Int(v))" for v in values],
        yticks=ytick_values,
        ytickformat=values -> ["$(round(v * 100, sigdigits=3))%" for v in values],
        yscale=log10
    )
    survival = 1 .- cumulative.(dinheiro_gasto)
    lines!(ax2, dinheiro_gasto[1:end-1], survival[1:end-1], color=:blue, linewidth=2)
    save("album_figurinhas.png", figure)

    return figure
end
