process PYSCENIC_GRN {
    tag "$meta.id"
    label 'process_high'

    conda "${moduleDir}/environment.yml"
    container "${ workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container ?
        'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/f7/f71fd245fa75768364f5e8535009ba7b2f6e63e44f6320fa8218c52f1ac96cb9/data':
        'community.wave.seqera.io/library/pyscenic_pandas_python_setuptools:f3cf824273be1e3c' }"

    input:
    tuple val(meta), path(exp)
    path tfs

    output:
    tuple val(meta), path("*.adjacencies.csv"), emit: grn
    tuple val("${task.process}"), val('pyscenic'), eval("python3 -c \"import importlib.metadata; print(importlib.metadata.version('pyscenic'))\""), topic: versions, emit: versions_pyscenic

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    pyscenic grn \\
        $args \\
        --num_workers $task.cpus \\
        -o ${prefix}.adjacencies.csv \\
        $exp \\
        $tfs
    """

    stub:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    echo $args
    cat <<'EOF' > ${prefix}.adjacencies.csv
    TF,target,importance
    FOXA1,ALB,12.3456
    HNF4A,APOA1,10.9876
    SOX9,KRT19,8.7654
    EOF
    """
}
