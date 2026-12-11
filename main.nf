process CLAIRS_TO_CALL {
    // TODO SET CONTAINER TO FIXED VERSION

    container "ghcr.io/chusj-pigu/clairsto:32908b7a702353b94cb595160a88ee05620015eb"

    label 'process_high'                    // nf-core labels
    label "process_medium_high_cpu"       // Label for mpgi drac cpu alloc
    label "process_highest_memory"         // Label for mpgi drac memory alloc
    label "process_medium_low_time"
    label "singleton" // This process is a singleton, so it will not run in parallel

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        path(bed)
    tuple val(meta2), path(ref)
    tuple val(meta3), path(fai)
    val(model)

    output:
    tuple val(meta),
        path("${meta.id}/snv*.vcf.gz"),
        emit: snv
    tuple val(meta),
        path("${meta.id}/indel*.vcf.gz"),
        emit: indel
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def regions = bed ? "--bed_fn ${bed}" : ""
    """
    run_clairs_to \\
        ${args} \\
        --threads ${task.cpus} \\
        -s ${prefix} \\
        --tumor_bam_fn ${bam} \\
        --ref_fn ${ref} \\
        --platform ${model} \\
        ${regions} \\
        -o ${prefix}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        ClairS-TO: \$(echo \$(run_clairs_to -v 2>&1) | awk '{ print \$2}')
    END_VERSIONS
    """
}
