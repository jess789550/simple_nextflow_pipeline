# simple_nextflow_pipeline
Simple NextFlow Pipeline

AI was used to help build this pipeline: https://cloud.seqera.io/, DeepAI, ChatGPT

## How to run
Get data from https://github.com/hartwigmedical/testdata and put it in a sub-folder called "data" after cloning this repo.

```
# Run the pipeline
nextflow run main.nf -profile local

 N E X T F L O W   ~  version 26.10.7

Launching `main.nf` [soggy_church] revision: 3477d7f28c

BWA-MEM2 index found. Skipping indexing.
executor >  local (15)
[2d/82d93d] process > BWA_MEM (3)              [100%] 3 of 3 ✔
[7b/9f5c21] process > SAMTOOLS_SORT (3)        [100%] 3 of 3 ✔
[b4/fd7d94] process > SAMTOOLS_INDEX (3)       [100%] 3 of 3 ✔
[2e/29e942] process > GATK_HAPLOTYPECALLER (1) [100%] 3 of 3 ✔
[ed/92c295] process > VEP (1)                  [100%] 3 of 3 ✔
Completed at: 30-Nov-2026 11:56:08
Duration    : 5m 34s
CPU hours   : 5.1
Succeeded   : 15
```

## Run Tests
Get test data from /data/dev/jess/test-datasets/data/genomics/homo_sapiens/genome/ (modules branch)
```
# Index FASTA /data/dev/jess/test-datasets/data/genomics/homo_sapiens/genome/genome.fasta
docker run --rm \
  -v "$PWD:/data" -w /data \
  dceoy/bwa-mem2 index genome.fasta

# Change naming of test file
cp /data/dev/jess/test-datasets/data/genomics/homo_sapiens/illumina/fastq/test_1.fastq.gz /data/dev/jess/test-datasets/data/genomics/homo_sapiens/illumina/fastq/test_S1_L001_R1_001.fastq.gz

cp /data/dev/jess/test-datasets/data/genomics/homo_sapiens/illumina/fastq/test_2.fastq.gz /data/dev/jess/test-datasets/data/genomics/homo_sapiens/illumina/fastq/test_S1_L001_R2_001.fastq.gz

# https://www.nf-test.com/docs/getting-started/
nf-test test

🚀 nf-test 0.9.5
https://www.nf-test.com
Please cite: https://doi.org/10.1093/gigascience/giaf130
(c) 2021 - 2026 Lukas Forer and Sebastian Schoenherr

Warning: Tracing is disabled. `workflow.trace` is not supported.

Test Workflow main.nf

  Test [8e581f2b] 'Should run without failures' PASSED (3.911s)

Test Process BWA_INDEX

  Test [2b246eeb] 'Should run without failures' PASSED (5.415s)

Test Process BWA_MEM

  Test [b528e360] 'Should run without failures' PASSED (13.014s)

Test Process GATK_HAPLOTYPECALLER

  Test [49002ff2] 'Should run without failures' PASSED (7.282s)

Test Process SAMTOOLS_INDEX

  Test [f0f3b3ce] 'Should run without failures' PASSED (3.961s)

Test Process SAMTOOLS_SORT

  Test [4396515f] 'Should run without failures' PASSED (4.568s)

Test Process VEP

  Test [b18c9581] 'Should run without failures' PASSED (5.135s)


SUCCESS: Executed 7 tests in 43.318s
```

## Upload to DNAnexus as applet and run
```
# https://documentation.dnanexus.com/user/running-apps-and-workflows/running-nextflow-pipelines
dx build --nextflow . --destination Jess-training-resources:/nextflow/simple_nextflow_pipeline

# Run pipeline
dx run --priority normal nextflow/simple_nextflow_pipeline -inextflow_pipeline_params="-profile dnanexus" 
```
