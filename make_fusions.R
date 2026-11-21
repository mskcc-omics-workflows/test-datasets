#!/usr/bin/env Rscript
# Builds the synthetic Arriba tables for the mskcc-omics-workflows
# arriba/flagdupes nf-test. No patient data: PTD/KDD/ITD rows are placed on
# exon boundaries of Ensembl GRCh38.111 canonical transcripts; the BCR::ABL1
# and TP53 rows use fixed public reference coordinates.
#
# Usage: Rscript make_fusions.R Homo_sapiens.GRCh38.111.subset.gtf.gz <outdir>
suppressPackageStartupMessages(library(data.table))

args     <- commandArgs(trailingOnly = TRUE)
gtf_path <- args[1]
outdir   <- args[2]

gtf <- fread(cmd = sprintf("gzip -cd %s | awk -F'\\t' '$3 == \"exon\" && /Ensembl_canonical/'",
                           shQuote(gtf_path)),
             sep = "\t", header = FALSE, quote = "",
             col.names = c("chr", "source", "feature", "start", "end",
                           "score", "strand", "frame", "attr"))
get_attr <- function(key) sub(paste0('.*', key, ' "([^"]*)".*'), "\\1", gtf$attr)
ex <- gtf[, .(chr, start, end, strand,
              gene = get_attr("gene_name"),
              exon = as.integer(get_attr("exon_number")))]

exon <- function(g, k) {
  r <- ex[gene == g & exon == k]
  if (nrow(r) != 1) stop("expected one canonical exon ", k, " for ", g)
  r
}
# first / last base of an exon in transcript order
first_base <- function(r) if (r$strand == "+") r$start else r$end
last_base  <- function(r) if (r$strand == "+") r$end   else r$start
bp <- function(chr, pos) sprintf("chr%s:%d", chr, pos)

# Back-splice duplication of exons s..e: breakpoint1 = donor side (last base
# of exon e), breakpoint2 = acceptor side (first base of exon s).
dup_row <- function(g, s, e) {
  d <- exon(g, e); a <- exon(g, s)
  list(g, g, bp(d$chr, last_base(d)), bp(a$chr, first_base(a)), "duplication")
}
# ITD of `size` bp starting `offset` bp into exon k (genomic order).
itd_row <- function(g, k, offset, size) {
  r  <- exon(g, k)
  lo <- r$start + offset
  hi <- lo + size
  if (hi > r$end) stop(g, " exon ", k, " is too short for this ITD")
  list(g, g, bp(r$chr, hi), bp(r$chr, lo), "duplication/ITD")
}
fixed_row <- function(g1, g2, b1, b2, type) list(g1, g2, b1, b2, type)

arriba_cols <- c("#gene1", "gene2", "strand1(gene/fusion)", "strand2(gene/fusion)",
                 "breakpoint1", "breakpoint2", "site1", "site2", "type",
                 "split_reads1", "split_reads2", "discordant_mates",
                 "coverage1", "coverage2", "confidence", "reading_frame", "tags",
                 "retained_protein_domains", "closest_genomic_breakpoint1",
                 "closest_genomic_breakpoint2", "gene_id1", "gene_id2",
                 "transcript_id1", "transcript_id2", "direction1", "direction2",
                 "filters", "fusion_transcript", "peptide_sequence", "read_identifiers")

to_arriba <- function(rows, confidence) {
  d <- rbindlist(lapply(rows, function(r)
         setNames(as.list(r), c("gene1", "gene2", "breakpoint1", "breakpoint2", "type"))))
  out <- data.table(matrix(".", nrow(d), length(arriba_cols)))
  setnames(out, arriba_cols)
  out[, `#gene1` := d$gene1]
  out[, gene2 := d$gene2]
  out[, breakpoint1 := d$breakpoint1]
  out[, breakpoint2 := d$breakpoint2]
  out[, type := d$type]
  out[, split_reads1 := "10"]
  out[, split_reads2 := "12"]
  out[, discordant_mates := "5"]
  out[, confidence := confidence]
  out[, read_identifiers := sprintf("synread%d_1,synread%d_2", seq_len(.N), seq_len(.N))]
  out
}

fusions <- list(
  dup_row("KMT2A", 2, 8),     # KMT2A-PTD, canonical
  dup_row("EGFR", 18, 25),    # EGFR-KDD, canonical
  itd_row("FLT3", 14, 20, 30),# FLT3-ITD
  dup_row("KMT2A", 2, 15),    # not called: end exon outside KMT2A-PTD range
  fixed_row("BCR", "ABL1", "chr22:23290413", "chr9:130714455", "translocation")
)
discarded <- list(
  dup_row("MET", 15, 19),     # MET-KDD, canonical; only with the discarded input
  fixed_row("TP53", "TP53", "chr17:7675000", "chr17:7673000", "duplication")  # non-target, dropped by awk
)

fus_tab <- to_arriba(fusions, "high")
# filters: KMT2A-PTD without a duplicates() count, EGFR-KDD with one
fus_tab[1, filters := "mismappers(2)"]
fus_tab[2, filters := "duplicates(3),mismappers(1)"]
fwrite(fus_tab, file.path(outdir, "fusions.tsv"), sep = "\t", quote = FALSE)
fwrite(to_arriba(discarded, "low"), file.path(outdir, "fusions.discarded.tsv"),
       sep = "\t", quote = FALSE)
