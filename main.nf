nextflow.enable.dsl = 2

// Load modules
include { BWA_INDEX } from './modules/local/bwa/index/main.nf'
include { BWA_MEM } from './modules/local/bwa/mem/main.nf'
include { SAMTOOLS_SORT } from './modules/local/samtools/sort/main.nf'
include { SAMTOOLS_INDEX } from './modules/local/samtools/index/main.nf'
include { GATK_HAPLOTYPECALLER } from './modules/local/gatk_haplotypecaller/main.nf'
include { VEP } from './modules/local/vep/main.nf'

// Define the workflow
workflow {
    main: 

    // Parse the samplesheet and create a channel of metadata
    ch_meta = channel.fromPath(params.samplesheet)
        .splitCsv(header: true)
        .map { row ->
            def meta = [ id: row.Sample_ID, name: row.Sample_Name, project: row.Sample_Project ]
            [ meta.name, meta ]
        }
    
    // Parse the FASTQ files and create a channel of reads
    ch_reads = channel.fromFilePairs("${params.fastq_dir}/*_R{1,2}_001.fastq.gz", checkIfExists: true)
        .map { name, reads -> [ name.replaceFirst(/_S\d+_L\d{3}$/, ''), reads ] }
    
    // Join the metadata and reads channels to create a channel of input tuples  
    ch_input = ch_meta
        .join(ch_reads)
        .map { _key, meta, reads -> [ meta, reads ] }
    
    // Define the reference genome and its associated index files
    def fasta = file(params.reference_genome, checkIfExists: true)
    def dict = file(params.ref_dict, checkIfExists: true)
    def fai = file(params.ref_fasta_index, checkIfExists: true)

    // Required BWA-MEM2 index files
    def bwa_index_files = [
        params.ref_fasta_amb,
        params.ref_fasta_ann,
        params.ref_fasta_bwt,
        params.ref_fasta_pac,
        params.ref_fasta_0123
    ]

    // Check whether all index files have been supplied
    def index_exists = bwa_index_files.every {
        it != null && it.toString().trim() != ''
    }

    // Create the index channel
    def ch_bwa_index

    if (index_exists) {
        log.info "BWA-MEM2 index found. Skipping indexing."

        ch_bwa_index = channel.value(
            tuple(
                fasta,
                file(params.ref_fasta_amb),
                file(params.ref_fasta_ann),
                file(params.ref_fasta_pac),
                file(params.ref_fasta_bwt),
                file(params.ref_fasta_0123)
            )
        )

    } else {
        log.info "BWA-MEM2 index missing. Building index."

        BWA_INDEX(fasta)
        ch_bwa_index = BWA_INDEX.out
    }
    
    // Align reads using BWA-MEM
    BWA_MEM(ch_input, ch_bwa_index)
    
    // Sort the BAM files using SAMTOOLS_SORT
    SAMTOOLS_SORT(BWA_MEM.out.bam)
    
    // Index the sorted BAM files using SAMTOOLS_INDEX
    SAMTOOLS_INDEX(SAMTOOLS_SORT.out.sorted_bam)

    // Call variants using GATK_HAPLOTYPECALLER
    GATK_HAPLOTYPECALLER(SAMTOOLS_SORT.out.sorted_bam, SAMTOOLS_INDEX.out.sorted_bai, fasta, dict, fai)

    // Annotate variants using VEP
    VEP(GATK_HAPLOTYPECALLER.out.vcf, SAMTOOLS_INDEX.out.sorted_bai)

    publish:
    bams = BWA_MEM.out.bam
    sorted_bams = SAMTOOLS_SORT.out.sorted_bam
    vcfs = GATK_HAPLOTYPECALLER.out.vcf
    annotated_vcfs = VEP.out.annotated_vcf
} 

output {
    bams {
        path { meta, bam -> "bams/${meta.name}" }
        index {
            path 'bams.csv'
            header false
        }
    }
    sorted_bams {
        path { meta, sorted_bam -> "sorted_bams/${meta.name}" }
        index {
            path 'sorted_bams.csv'
            header false
        }
    }
    vcfs {
        path { meta, vcf -> "vcfs/${meta.name}" }
        index {
            path 'vcfs.csv'
            header false
        }
    }
    annotated_vcfs {
        path { meta, annotated_vcf -> "annotated_vcfs/${meta.name}" }
        index {
            path 'annotated_vcfs.csv'
            header false
        }
    }    
}
