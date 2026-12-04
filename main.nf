// ============================================================================
// Marlin classifier processes
// ============================================================================

process CLASSY_MARLIN {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"                    // nf-core label
    label "process_medium_cpu"                 // Label for mpgi drac cpu alloc
    label "process_medium_low_memory"        // Label for mpgi drac memory alloc
    label "process_low_time"          // Label for mpgi drac time alloc

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        val(genome),
        path(ref)

    output:
    tuple val(meta),
        path("*pies.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*class_pie.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def threads = task.cpus
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    classy marlin \\
        -i ${bam} \\
        -o ${prefix}_marlin_classification.json \\
        --min-read-length 500 \\
        --model /opt/classy/models/MARLIN/marlin_v1.model.hdf5 \\
        --annotations /opt/classy/models/MARLIN/marlin_v1.class_annotations.xlsx \\
        --resolution per-motif \\
        --motif CpG:CG \\
        --min-mapq 20 \\
        --use-pileup \\
        --pileup-threads ${threads} \\
        --reference ${ref} \\
        --sample ${prefix} \\
        --features /opt/classy/models/MARLIN/marlin_v1.features.RData \\
        --genome ${ref_id} \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        Marlin: v1.0
    END_VERSIONS
    """

    stub:
    """
    test -f /opt/classy/models/MARLIN/marlin_v1.model.hdf5
    test -f /opt/classy/models/MARLIN/marlin_v1.class_annotations.xlsx
    test -f /opt/classy/models/MARLIN/marlin_v1.features.RData
    test -f /opt/classy/models/MARLIN/marlin_v1.probes_hg38.bed.gz
    touch ${meta.id}_class_pies.svg
    touch ${meta.id}_class_pie.html
    echo '{}' > ${meta.id}_marlin_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

process CLASSY_MARLIN_PILEUP {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        val(genome),
        path(pileup)

    output:
    tuple val(meta),
        path("*pies.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*class_pie.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    classy marlin \\
        --pileup-input ${pileup} \\
        -o ${prefix}_marlin_classification.json \\
        --sample ${prefix} \\
        --min-read-length 500 \\
        --model /opt/classy/models/MARLIN/marlin_v1.model.hdf5 \\
        --annotations /opt/classy/models/MARLIN/marlin_v1.class_annotations.xlsx \\
        --resolution per-motif \\
        --motif CpG:CG \\
        --genome ${ref_id} \\
        --features /opt/classy/models/MARLIN/marlin_v1.features.RData \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        Marlin: v1.0
    END_VERSIONS
    """

    stub:
    """
    test -f /opt/classy/models/MARLIN/marlin_v1.model.hdf5
    test -f /opt/classy/models/MARLIN/marlin_v1.class_annotations.xlsx
    test -f /opt/classy/models/MARLIN/marlin_v1.features.RData
    test -f /opt/classy/models/MARLIN/marlin_v1.probes_hg38.bed.gz
    touch ${meta.id}_class_pies.svg
    touch ${meta.id}_class_pie.html
    echo '{}' > ${meta.id}_marlin_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

// ============================================================================
// CrossNN classifier processes
// ============================================================================

process CLASSY_CROSSNN_CAPER {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"                    // nf-core label
    label "process_medium_cpu"                 // Label for mpgi drac cpu alloc
    label "process_medium_low_memory"        // Label for mpgi drac memory alloc
    label "process_low_time"          // Label for mpgi drac time alloc

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        val(genome),
        path(ref)

    output:
    tuple val(meta),
        path("*pies.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    classy crossnn \\
        -i ${bam} \\
        -o ${prefix}_crossnn_Capper_et_al_classification.json \\
        --sample ${prefix} \\
        --use-pileup \\
        --motif "CpG:CG" \\
        --reference ${ref} \\
        --crossnn-probes-genome hg19 \\
        --crossnn-alignment-genome ${ref_id} \\
        --crossnn-model /opt/classy/models/crossNN/runtime/Capper_et_al.safetensors \\
        --crossnn-embedding /opt/classy/models/crossNN/runtime/Capper_et_al_embedding.json \\
        --crossnn-dictionary /opt/classy/models/crossNN/static/Capper_et_al_dictionary.txt \\
        --crossnn-training-set Capper_et_al \\
        --crossnn-cutoff 0.2 \\
        --emit-crossnn-votes \\
        --emit-crossnn-tsne \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        CrossNN: Capper_et_al
    END_VERSIONS
    """

    stub:
    """
    test -f /opt/classy/models/crossNN/runtime/Capper_et_al.safetensors
    test -f /opt/classy/models/crossNN/runtime/Capper_et_al_embedding.json
    test -f /opt/classy/models/crossNN/static/450K_hg19.bed
    test -f /opt/classy/models/crossNN/static/Capper_et_al_dictionary.txt
    touch ${meta.id}_class_pies.svg
    touch ${meta.id}_class_pie.html
    echo '{}' > ${meta.id}_crossnn_Capper_et_al_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

process CLASSY_CROSSNN_CAPER_PILEUP {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        val(genome),
        path(pileup)

    output:
    tuple val(meta),
        path("*pies.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    classy crossnn \\
        --pileup-input ${pileup} \\
        -o ${prefix}_crossnn_Capper_et_al_classification.json \\
        --sample ${prefix} \\
        --motif "CpG:CG" \\
        --crossnn-probes-genome hg19 \\
        --crossnn-alignment-genome ${ref_id} \\
        --crossnn-model /opt/classy/models/crossNN/runtime/Capper_et_al.safetensors \\
        --crossnn-embedding /opt/classy/models/crossNN/runtime/Capper_et_al_embedding.json \\
        --crossnn-dictionary /opt/classy/models/crossNN/static/Capper_et_al_dictionary.txt \\
        --crossnn-training-set Capper_et_al \\
        --crossnn-cutoff 0.2 \\
        --emit-crossnn-votes \\
        --emit-crossnn-tsne \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        CrossNN: Capper_et_al
    END_VERSIONS
    """

    stub:
    """
    test -f /opt/classy/models/crossNN/runtime/Capper_et_al.safetensors
    test -f /opt/classy/models/crossNN/runtime/Capper_et_al_embedding.json
    test -f /opt/classy/models/crossNN/static/450K_hg19.bed
    test -f /opt/classy/models/crossNN/static/Capper_et_al_dictionary.txt
    touch ${meta.id}_class_pies.svg
    touch ${meta.id}.html
    echo '{}' > ${meta.id}_crossnn_Capper_et_al_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

process CLASSY_CROSSNN_PANCAN {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"                    // nf-core label
    label "process_medium_cpu"                 // Label for mpgi drac cpu alloc
    label "process_medium_low_memory"        // Label for mpgi drac memory alloc
    label "process_low_time"          // Label for mpgi drac time alloc

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        val(genome),
        path(ref)

    output:
    tuple val(meta),
        path("*pies.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    """
    classy crossnn \\
        -i ${bam} \\
        -o ${prefix}_crossnn_pancan_devel_v5i_classification.json \\
        --sample ${prefix} \\
        --use-pileup \\
        --motif "CpG:CG" \\
        --reference ${ref} \\
        --crossnn-probes-genome hg19 \\
        --crossnn-alignment-genome ${ref_id} \\
        --crossnn-model /opt/classy/models/crossNN/runtime/pancan_devel_v5i.safetensors \\
        --crossnn-embedding /opt/classy/models/crossNN/runtime/pancan_devel_v5i_embedding.json \\
        --crossnn-dictionary /opt/classy/models/crossNN/static/pancan_devel_v5i_dictionary.txt \\
        --crossnn-training-set pancan_devel_v5i \\
        --crossnn-cutoff 0.15 \\
        --emit-crossnn-votes \\
        --emit-crossnn-tsne \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        CrossNN: pancan_devel_v5i
    END_VERSIONS
    """

    stub:
    """
    test -f /opt/classy/models/crossNN/runtime/pancan_devel_v5i.safetensors
    test -f /opt/classy/models/crossNN/runtime/pancan_devel_v5i_embedding.json
    test -f /opt/classy/models/crossNN/static/450K_hg19.bed
    test -f /opt/classy/models/crossNN/static/pancan_devel_v5i_dictionary.txt
    touch ${meta.id}_class_pies.svg
    touch ${meta.id}.html
    echo '{}' > ${meta.id}_crossnn_pancan_devel_v5i_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

process CLASSY_CROSSNN_PANCAN_PILEUP {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        val(genome),
        path(pileup)

    output:
    tuple val(meta),
        path("*pies.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    """
    classy crossnn \\
        --pileup-input ${pileup} \\
        -o ${prefix}_crossnn_pancan_devel_v5i_classification.json \\
        --sample ${prefix} \\
        --motif "CpG:CG" \\
        --crossnn-probes-genome hg19 \\
        --crossnn-alignment-genome ${ref_id} \\
        --crossnn-model /opt/classy/models/crossNN/runtime/pancan_devel_v5i.safetensors \\
        --crossnn-embedding /opt/classy/models/crossNN/runtime/pancan_devel_v5i_embedding.json \\
        --crossnn-dictionary /opt/classy/models/crossNN/static/pancan_devel_v5i_dictionary.txt \\
        --crossnn-training-set pancan_devel_v5i \\
        --crossnn-cutoff 0.15 \\
        --emit-crossnn-votes \\
        --emit-crossnn-tsne \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        CrossNN: pancan_devel_v5i
    END_VERSIONS
    """

    stub:
    """
    test -f /opt/classy/models/crossNN/runtime/pancan_devel_v5i.safetensors
    test -f /opt/classy/models/crossNN/runtime/pancan_devel_v5i_embedding.json
    test -f /opt/classy/models/crossNN/static/450K_hg19.bed
    test -f /opt/classy/models/crossNN/static/pancan_devel_v5i_dictionary.txt
    touch ${meta.id}_class_pies.svg
    touch ${meta.id}.html
    echo '{}' > ${meta.id}_crossnn_pancan_devel_v5i_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

// ============================================================================
// Alma classifier processes
// ============================================================================

process CLASSY_ALMA {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        val(genome),
        path(ref)

    output:
    tuple val(meta),
        path("*.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    """
    classy alma \\
        -i ${bam} \\
        -o ${prefix}_alma_classification.json \\
        --sample ${prefix} \\
        --reference ${ref} \\
        --use-pileup \\
        --motif "CpG:CG" \\
        --alma-model-root /opt/classy/models/alma \\
        --alma-data-dir /opt/classy/models/alma/probes \\
        --alma-probes-genome hg38 \\
        --alma-alignment-genome ${ref_id} \\
        --emit-alma-probabilities \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        Alma: bundled
    END_VERSIONS
    """

    stub:
    """
    test -d /opt/classy/models/alma
    test -f /opt/classy/models/alma/probes/cpg_coordinates_hg38.bed.gz
    touch ${meta.id}.svg
    touch ${meta.id}.html
    echo '{}' > ${meta.id}_alma_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

process CLASSY_ALMA_PILEUP {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        val(genome),
        path(pileup)

    output:
    tuple val(meta),
        path("*.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    """
    classy alma \\
        --pileup-input ${pileup} \\
        -o ${prefix}_alma_classification.json \\
        --sample ${prefix} \\
        --motif "CpG:CG" \\
        --alma-model-root /opt/classy/models/alma \\
        --alma-data-dir /opt/classy/models/alma/probes \\
        --alma-probes-genome hg38 \\
        --alma-alignment-genome ${ref_id} \\
        --emit-alma-probabilities \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        Alma: bundled
    END_VERSIONS
    """

    stub:
    """
    test -d /opt/classy/models/alma
    test -f /opt/classy/models/alma/probes/cpg_coordinates_hg38.bed.gz
    touch ${meta.id}.svg
    touch ${meta.id}.html
    echo '{}' > ${meta.id}_alma_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

// ============================================================================
// M-PACT classifier processes
// ============================================================================

process CLASSY_MPACT {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        val(genome),
        path(ref)

    output:
    tuple val(meta),
        path("*.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    """
    classy mpact \\
        -i ${bam} \\
        -o ${prefix}_mpact_classification.json \\
        --sample ${prefix} \\
        --reference ${ref} \\
        --use-pileup \\
        --motif "CpG:CG" \\
        --mpact-model-root /opt/classy/models/MPACT \\
        --mpact-manifest /opt/classy/models/MPACT/runtime/model.json \\
        --mpact-probes-genome hg38 \\
        --mpact-alignment-genome ${ref_id} \\
        --mpact-method max \\
        --mpact-cutoff 0.7 \\
        --emit-mpact-probabilities \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        MPACT: bundled
    END_VERSIONS
    """

    stub:
    """
    test -d /opt/classy/models/MPACT
    test -f /opt/classy/models/MPACT/runtime/model.json
    test -f /opt/classy/models/MPACT/probes/probes_hg38.bed
    touch ${meta.id}.svg
    touch ${meta.id}.html
    echo '{}' > ${meta.id}_mpact_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

process CLASSY_MPACT_PILEUP {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        val(genome),
        path(pileup)

    output:
    tuple val(meta),
        path("*.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    """
    classy mpact \\
        --pileup-input ${pileup} \\
        -o ${prefix}_mpact_classification.json \\
        --sample ${prefix} \\
        --motif "CpG:CG" \\
        --mpact-model-root /opt/classy/models/MPACT \\
        --mpact-manifest /opt/classy/models/MPACT/runtime/model.json \\
        --mpact-probes-genome hg38 \\
        --mpact-alignment-genome ${ref_id} \\
        --mpact-method max \\
        --mpact-cutoff 0.7 \\
        --emit-mpact-probabilities \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        MPACT: bundled
    END_VERSIONS
    """

    stub:
    """
    test -d /opt/classy/models/MPACT
    test -f /opt/classy/models/MPACT/runtime/model.json
    test -f /opt/classy/models/MPACT/probes/probes_hg38.bed
    touch ${meta.id}.svg
    touch ${meta.id}.html
    echo '{}' > ${meta.id}_mpact_classification.json
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

// ============================================================================
// Combined classifier processes
// ============================================================================

process CLASSY_COMBINED {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_mid_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        path(bam),
        path(bai),
        val(genome),
        path(ref),
        val(tumor_type)

    output:
    tuple val(meta),
        path("*combined_blood.svg"),
        emit:svg_blood
    tuple val(meta),
        path("*combined_brain.svg"),
        emit:svg_brain
    tuple val(meta),
        path("*combined_solid.svg"),
        emit:svg_solid
    tuple val(meta),
        path("*combined_classification.json"),
        emit:json_combined
    tuple val(meta),
        path("*combined_task_pies.svg"),
        emit:svg_combined
    tuple val(meta),
        path("*nanomix_pie.svg"),
        emit:svg_nanomix, optional:true
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def threads = task.cpus
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    def exclude = tumor_type in ["brain", "other"] ? "" : "--exclude sturgeon"
    """
    classy combined \\
        -i ${bam} \\
        -o ${prefix}_combined_classification.json \\
        ${exclude} \\
        --sample ${prefix} \\
        --reference ${ref} \\
        --use-pileup \\
        --motif "CpG:CG" \\
        --genome ${ref_id} \\
        --pileup-threads ${threads} \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        Combined: bundled
    END_VERSIONS
    """

    stub:
    """
    test -d /opt/classy/models/alma
    test -d /opt/classy/models/MPACT
    test -f /opt/classy/models/MPACT/runtime/model.json
    echo '{}' > ${meta.id}_combined_classification.json
    echo '{}' > ${meta.id}_combined_classification_lamprey.json
    echo '{}' > ${meta.id}_combined_classification_mpact.json
    touch ${meta.id}_combined_classification_mpact_mpact_pie.svg
    touch ${meta.id}_combined_classification_mpact_mpact_pie.html
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}

process CLASSY_COMBINED_PILEUP {
    container "${params.classy_container ?: 'ghcr.io/chusj-pigu/classy-slim:sha-71c699b'}"
    label "classy"
    label "process_low"
    label "process_medium_cpu"
    label "process_medium_low_memory"
    label "process_low_time"

    tag "$meta.id"

    input:
    tuple val(meta),
        val(genome),
        path(pileup)

    output:
    tuple val(meta),
        path("*.svg"),
        emit:svg
    tuple val(meta),
        path("*json"),
        emit:json
    tuple val(meta),
        path("*.html"),
        emit:html
    path "versions.yml",
        emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def ref_id = genome.id == "hs1" ? 't2t' : genome.id
    """
    classy combined \\
        --pileup-input ${pileup} \\
        -o ${prefix}_combined_classification.json \\
        --sample ${prefix} \\
        --motif "CpG:CG" \\
        --genome ${ref_id} \\
        ${args}

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: Pre-release
        modkit: \$( modkit --version  | awk '{print \$2}')
        Combined: bundled
    END_VERSIONS
    """

    stub:
    """
    test -d /opt/classy/models/alma
    test -d /opt/classy/models/MPACT
    test -f /opt/classy/models/MPACT/runtime/model.json
    echo '{}' > ${meta.id}_combined_classification.json
    echo '{}' > ${meta.id}_combined_classification_lamprey.json
    echo '{}' > ${meta.id}_combined_classification_mpact.json
    touch ${meta.id}_combined_classification_mpact_mpact_pie.svg
    touch ${meta.id}_combined_classification_mpact_mpact_pie.html
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        classy: stub
    END_VERSIONS
    """
}
