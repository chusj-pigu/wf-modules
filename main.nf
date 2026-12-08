process NASVAR_PIPELINE {
    // TODO SET CONTAINER TO FIXED VERSION

    container "ghcr.io/chusj-pigu/nasvar:b2ec2a90eeeff90695e056c12d13cf122d537663"

    label 'process_medium'                    // nf-core labels
    label "process_medium_cpu"                 // Label for mpgi drac cpu alloc
    label "process_medium_mid_memory"         // Label for mpgi drac memory alloc
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        path(enriched_bed, stageAs: 'bed_enriched/*'),
        path(targets_bed, stageAs: 'bed_target/*'),
        path(maf)
    tuple val(meta2), path(fasta)
    tuple val(meta3), path(fai)

    output:
    tuple val(meta), path("*.result.json"),               emit: json
    tuple val(meta), path("*.report.md"),                 emit: report_md
    tuple val(meta), path("*.report.html"),               emit: report_html
    tuple val(meta), path("*.maf"),                       emit: maf
    tuple val(meta), path("*.coverage.tsv"),              emit: coverage_tsv,             optional: true
    tuple val(meta), path("*.coverage.gc_adjusted.tsv"),  emit: coverage_gc_adjusted_tsv, optional: true
    tuple val(meta), path("*.coverage_100k.bin"),         emit: coverage_bin,             optional: true
    tuple val(meta), path("*.breakpoints.fa"),            emit: breakpoints,              optional: true
    tuple val(meta), path("*.karyotype.svg"),                    emit: karyotype_svg,               optional: true
    tuple val(meta), path("*.karyotype.gc_corrected.svg"),       emit: karyotype_gc_corrected_svg,  optional: true
    tuple val(meta), path("*.karyotype_baf.gc_corrected.svg"),   emit: karyotype_baf_svg,           optional: true
    tuple val(meta), path("*.gc_vs_coverage.svg"),               emit: gc_vs_coverage_svg,          optional: true
    tuple val(meta), path("*.gc_vs_coverage.gc_corrected.svg"),  emit: gc_vs_coverage_gc_corrected_svg, optional: true
    path "versions.yml", emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args   = task.ext.args   ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"

    // Everything genome-specific lives here
    def genomes = [
        hg38: [
            repeats  : "hg38_repeats_cen_sat_dups.allN_PAR1_noisyMAF.bed",
            gff      : "GCF_000001405.40_GRCh38.p14_genomic.gff",
            reference: "GRCh38_reference.json",
            config   : "peds_leukemia_config.GRCh38.json",
        ],
        hs1: [
            repeats  : "repeats_hs1.bed",
            gff      : "GCF_009914755.1_T2T-CHM13v2.0_genomic.gff",
            reference: "T2T-CHM13v2.0_reference.json",
            config   : "peds_leukemia_config.json",
        ],
    ]
    def g = genomes[meta2.id]

    def files_dir  = "/app/nasvar/files"
    def config_dir = "/app/nasvar/config"
    def to_unzip   = [g.repeats, g.gff]
    """
    for f in ${to_unzip.join(' ')}; do
        gunzip -c ${files_dir}/\${f}.gz > \${f}
    done

    nasvar pipeline \\
        ${bam} \\
        ${g.repeats} \\
        ${enriched_bed} \\
        ${maf} \\
        ${targets_bed} \\
        ${fasta} \\
        ${g.gff} \\
        ${prefix} \\
        --config ${config_dir}/${g.config} \\
        --reference ${config_dir}/${g.reference} \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        nasvar: \$(echo \$(nasvar --version 2>&1) | awk '{print \$NF}' )
    END_VERSIONS
    """
}

process NASVAR_COVERAGE {
    // TODO SET CONTAINER TO FIXED VERSION

    container "ghcr.io/chusj-pigu/nasvar:b2ec2a90eeeff90695e056c12d13cf122d537663"

    label 'medium'
    label 'process_low'
    label 'process_medium_low_cpu'
    label 'process_medium_low_memory'
    label 'process_low_time'

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        val(genome)

    output:
    tuple val(meta),
        path("*.coverage.tsv"),
        emit: cov
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def build = genome == 'hs1' ? 'chm13' : 'hg38'
    def repeats = genome == 'hs1' ? 'repeats_hs1.bed' : 'hg38_repeats_cen_sat_dups.allN_PAR1_noisyMAF.bed'
    def ref_conf = genome == 'hs1' ? 'T2T-CHM13v2.0_reference.json' : 'GRCh38_reference.json'
    """
    gzip -dc /app/nasvar/files/${repeats}.gz > ${repeats}
    nasvar coverage \\
        --bam ${bam} \\
        --reference /app/nasvar/config/${ref_conf} \\
        --repeats ${repeats} \\
        --out-prefix ${prefix}
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        nasvar: \$(echo \$(nasvar --version 2>&1) | awk '{print \$NF}' )
    END_VERSIONS
    """
}

process NASVAR_KARYOTYPE {
    // TODO SET CONTAINER TO FIXED VERSION

    container "ghcr.io/chusj-pigu/nasvar:b2ec2a90eeeff90695e056c12d13cf122d537663"

    label 'medium'
    label 'process_low'
    label 'process_medium_low_cpu'
    label 'process_medium_low_memory'
    label 'process_low_time'

    tag "$meta.id"

    input:
    tuple val(meta),
        path(cov),
        val(genome),
        path(maf),
        path(maf_sites)

    output:
    tuple val(meta),
        path("*.result.json"),
        emit: json
    tuple val(meta),
        path("*.gc_vs_coverage.gc_corrected.svg"),
        emit: cov_gc_corrected_svg
    tuple val(meta),
        path("*.gc_vs_coverage.svg"),
        emit: cov_svg
    tuple val(meta),
        path("*.karyotype.gc_corrected.svg"),
        emit: karyo_gc_corrected_svg
    tuple val(meta),
        path("*.karyotype.svg"),
        emit: karyo_svg
    tuple val(meta),
        path("*karyotype_baf.gc_corrected.svg"),
        emit: karyo_baf

    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_conf = genome == 'hs1' ? 'T2T-CHM13v2.0_reference.json' : 'GRCh38_reference.json'
    def conf = genome == 'hs1' ? 'peds_leukemia_config.json' : 'peds_leukemia_config.GRCh38.json'
    """
    nasvar karyotype \\
        --coverage ${cov} \\
        --out-prefix ${prefix} \\
        --config /app/nasvar/config/${conf} \\
        --reference /app/nasvar/config/${ref_conf} \\
        --maf ${maf} \\
        --sites ${maf_sites} \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        nasvar: \$(echo \$(nasvar --version 2>&1) | awk '{print \$NF}' )
    END_VERSIONS
    """
}

process NASVAR_MAF {
    // TODO SET CONTAINER TO FIXED VERSION

    container "ghcr.io/chusj-pigu/nasvar:b2ec2a90eeeff90695e056c12d13cf122d537663"

    label 'medium'
    label 'process_low'
    label 'process_medium_low_cpu'
    label 'process_medium_low_memory'
    label 'process_low_time'

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        path(bed),
        path(maf),
        val(genome)

    output:
    tuple val(meta),
        path("*.maf"),
        emit: maf

    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_conf = genome == 'hs1' ? 'T2T-CHM13v2.0_reference.json' : 'GRCh38_reference.json'
    """
    nasvar maf \\
        --reference /app/nasvar/config/${ref_conf} \\
        --bam ${bam} \\
        --out-prefix ${prefix} \\
        --enriched ${bed} \\
        --sites ${maf} \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        nasvar: \$(echo \$(nasvar --version 2>&1) | awk '{print \$NF}' )
    END_VERSIONS
    """
}

process BEDTOOLS_INTERSECT_MAF {

    container "ghcr.io/chusj-pigu/nasvar:b2ec2a90eeeff90695e056c12d13cf122d537663"

    label 'medium'
    label 'process_low'
    label 'process_medium_low_cpu'
    label 'process_medium_low_memory'
    label 'process_very_low_time'

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bed),
        val(genome),
        val(samples)

    output:
    tuple val(meta),
        val(samples),
        path("*maf_sites.tsv"),
        emit: maf_sites
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args   = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def build  = genome == 'hs1' ? 'chm13' : 'hg38'
    """
    # Normalize contig names to chr* for both builds:
    #   GRCh38 RefSeq  NC_0000NN.x  -> chrNN  (23 = X, 24 = Y; version-agnostic)
    #   T2T RefSeq     NC_0609NN.1  -> chr(NN-24)
    #   rCRS           NC_012920.1  -> chrM
    # chr* names pass through unchanged. Accessions from the wrong build fail the task.
    awk -v build=${build} 'BEGIN { OFS = "\\t" }
        /^(#|track|browser)/ { next }
        {
            c = \$1
            if (c ~ /^NC_0000[0-9][0-9]\\./) {
                n = substr(c, 8, 2) + 0
                if (build != "hg38") { print "ERROR: GRCh38 accession " c " found but genome is " build > "/dev/stderr"; exit 1 }
                if (n >= 1 && n <= 24) c = "chr" (n == 23 ? "X" : (n == 24 ? "Y" : n))
            } else if (c ~ /^NC_0609[0-9][0-9]\\./) {
                n = substr(c, 8, 2) - 24
                if (build != "chm13") { print "ERROR: T2T accession " c " found but genome is " build > "/dev/stderr"; exit 1 }
                if (n >= 1 && n <= 24) c = "chr" (n == 23 ? "X" : (n == 24 ? "Y" : n))
            } else if (c ~ /^NC_012920\\./) {
                c = "chrM"
            }
            print c, \$2, \$3
        }' ${bed} > ${prefix}.targets.chr.bed

    gzip -dc /app/nasvar/files/maf_sites_all_${build}.tsv.gz > maf_sites_all_${build}.tsv
    bedtools intersect \\
        $args \\
        -a <(awk '{ print \$1 "\\t" (\$2-1) "\\t" \$2 "\\t" \$3 "\\t" \$4 }' maf_sites_all_${build}.tsv) \\
        -b ${prefix}.targets.chr.bed \\
        | awk '{ print \$1 "\\t" \$3 "\\t" \$4 "\\t" \$5 }' \\
        > ${prefix}.maf_sites.tsv

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        bedtools: \$( bedtools --version | sed 's/bedtools v//' )
    END_VERSIONS
    """
}
