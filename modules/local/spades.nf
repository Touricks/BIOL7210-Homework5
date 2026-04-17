process SPADES {
    tag "$meta.id"
    container 'quay.io/biocontainers/spades:3.15.5--h95f258a_1'
    publishDir "${params.outdir}/spades", mode: 'copy'

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("${meta.id}/scaffolds.fasta"), emit: scaffolds, optional: true
    tuple val(meta), path("${meta.id}/contigs.fasta"),   emit: contigs,   optional: true
    tuple val(meta), path("${meta.id}/spades.log"),      emit: log

    script:
    def mem_gb = (task.memory ? task.memory.toGiga() : 4)
    """
    spades.py \\
        -1 ${reads[0]} \\
        -2 ${reads[1]} \\
        --only-assembler \\
        -o ${meta.id} \\
        -t ${task.cpus} \\
        -m ${mem_gb}
    """
}
