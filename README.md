Test datasets for HLA

## lohhla/

Small test datasets for the [`lohhla` module](https://github.com/mskcc-omics-workflows/modules/tree/develop/modules/msk/lohhla)
(LOH in HLA, [mskcc/lohhla](https://github.com/mskcc/lohhla) 1.1.7).

The tumor/normal pair is the public GIAB HG008 pancreatic cancer cell line
(HG008-T) and its matched normal (HG008-N-D), sliced from the NYGC Illumina WGS
GRCh37 alignments:
<https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/data_somatic/HG008/Liss_lab/NYGC_Illumina-WGS_20231023/>

| File | Description |
|------|-------------|
| `lohhla/HG008-T.hla.bam(.bai)` | Tumor, `HG008-T_Illumina_161x_GRCh37.bam` restricted to `6:29903000-29920000`, `6:31230000-31247000`, `6:31315000-31332000` (HLA-A, -C, -B ± flank). |
| `lohhla/HG008-N-D.hla.bam(.bai)` | Matched normal, `HG008-N-D_Illumina_118x_GRCh37.bam`, same regions. |
| `lohhla/hlahd_final.result.txt` | HLA class I calls in HLA-HD `*_final.result.txt` format: A\*02:01/A\*03:01, B\*07:02/B\*15:01, C\*03:04/C\*07:02. Typed from the normal slice with OptiType 1.3.5 (4-digit), written with the common third field. |
| `lohhla/abc_complete.fasta` | HLA-A/B/C allele FASTA from [hla-polysolver](https://github.com/jason-weirather/hla-polysolver/blob/master/data/abc_complete.fasta) (also in the lohhla container at `/lohhla/data/abc_complete.fasta`). |
| `lohhla/hla.subset.dat` | IMGT/HLA `hla.dat` from mskcc/lohhla 1.1.7 `data/hla.dat`, subset to the records for the six alleles above (full file is 73 MB). Used only for exon annotation in plots. |

Expected result: HG008-T has lost the A\*03:01-B\*07:02-C\*07:02 haplotype.
LOHHLA (`--minCoverageFilter 10`) reports loss of A\*03:01 and B\*07:02 (allele copy
number ~0.1 vs ~3 retained); at ~1,000 normal-heterozygous SNPs in these slices the
tumor major-allele fraction is ~0.95. LOHHLA does not report HLA-C for this pair
("No non-mismatch positions"), although raw read counts show the same loss.
Purity/ploidy used in the module test (0.99 / 3) are nominal values for a cell line.
