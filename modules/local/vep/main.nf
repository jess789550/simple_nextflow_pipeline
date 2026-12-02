process VEP {
    tag "${meta.id}"
    container 'jess789550/vep_with_cache:116-grch38'
    cpus 20
    memory '32 GB'
    
    input:
    tuple val(meta), path(vcf)
    tuple val(meta_again), path(bai)

    output:
    tuple val(meta), path("${meta.name}.annotated.txt"), emit: annotated_vcf

    script:
    """
    /opt/vep/src/ensembl-vep/vep \\
        --input_file ${vcf} \\
        --output_file ${meta.name}.annotated.txt \\
        --cache \\
        --offline \\
        --assembly GRCh38 \\
        --dir_cache ${params.vep_cache_dir} \\
        --dir_plugins ${params.vep_plugins_dir} \\
        --force_overwrite
    """
}
