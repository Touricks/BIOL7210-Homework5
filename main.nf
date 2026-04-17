#!/usr/bin/env nextflow
nextflow.enable.dsl = 2

include { FASTP        } from './modules/local/fastp.nf'
include { SPADES       } from './modules/local/spades.nf'
include { SEQKIT_STATS } from './modules/local/seqkit.nf'

workflow {
    if ( !params.reads ) {
        error "Missing required parameter --reads (or use -profile test)"
    }

    read_pairs_ch = Channel
        .fromFilePairs(params.reads, checkIfExists: true)
        .map { id, files -> tuple([id: id], files) }

    FASTP(read_pairs_ch)

    // Module 2 and Module 3 both consume FASTP.out.trimmed — Nextflow runs them in parallel.
    SPADES(FASTP.out.trimmed)
    SEQKIT_STATS(FASTP.out.trimmed)
}

workflow.onComplete {
    log.info ( workflow.success
        ? "Workflow completed successfully. Results in: ${params.outdir}"
        : "Workflow failed. See .nextflow.log" )
}
