process SEQKIT_STATS {
    tag "$meta.id"
    container 'quay.io/biocontainers/seqkit:2.8.2--h9ee0642_0'
    publishDir "${params.outdir}/seqkit", mode: 'copy'

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("${meta.id}.seqkit.stats.tsv"), emit: stats

    script:
    """
    seqkit stats -a -T -j ${task.cpus} ${reads} > ${meta.id}.seqkit.stats.tsv
    """
}
