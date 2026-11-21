# arriba_flagdupes

Test data for the `modules/msk/arriba/flagdupes` module (mskcc-omics-workflows/modules).

All data is synthetic or public reference data; nothing comes from a patient sample.

| File | Description |
|---|---|
| `fusions.tsv` | Synthetic Arriba `fusions.tsv`: KMT2A-PTD (e2-e8), EGFR-KDD (e18-e25), FLT3-ITD (exon 14), an uncalled KMT2A duplication (e2-e15) and a BCR::ABL1 translocation. |
| `fusions.discarded.tsv` | Synthetic Arriba `fusions.discarded.tsv`: MET-KDD (e15-e19) and a non-target TP53 duplication. |
| `fusions.discarded.tsv.gz` | `fusions.discarded.tsv`, gzipped (`gzip -n -9`), to test gzipped input. |
| `SJ.out.tab` | Synthetic STAR `SJ.out.tab` (bare contig names) for the junction fractions: EGFR donor with two junctions and an acceptor with multimappers, FLT3 (minus strand) with discordant donor/acceptor fractions, two rows one base off a real site (must not be counted), and nothing for KMT2A or MET. Hand-written; not produced by `make_fusions.R`. |
| `Homo_sapiens.GRCh38.111.subset.gtf.gz` | Ensembl GRCh38 release 111 GTF, restricted to the genes in `gene_rules.tsv` (all transcripts). |
| `gene_rules.tsv` | Per-gene PTD/KDD/ITD rules used by `flag_ptd_kdd_itd_arriba.R`. |
| `make_fusions.R` | Regenerates the two Arriba tables from the GTF subset. |

## Regenerate

```bash
genes=$(awk -F'\t' 'NR>1{print $1}' gene_rules.tsv | sort -u | paste -sd'|' -)
curl -fSL https://ftp.ensembl.org/pub/release-111/gtf/homo_sapiens/Homo_sapiens.GRCh38.111.gtf.gz \
  | gzip -cd | awk -F'\t' -v re='gene_name "('"$genes"')";' '/^#/ || $0 ~ re' \
  | gzip -n -9 > Homo_sapiens.GRCh38.111.subset.gtf.gz
Rscript make_fusions.R Homo_sapiens.GRCh38.111.subset.gtf.gz .
gzip -n -9 -kf fusions.discarded.tsv
```
