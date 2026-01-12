#!/opt/R/4.3.0/bin/Rscript
 
##### 1. PACKAGE MANAGEMENT #####
##### 1.1. Installation of packages #####

# biocManager
if(!("BiocManager" %in% installed.packages())) {
  install.packages("BiocManager", repos = "http://cran.us.r-project.org")
}

# optparse
if(!("optparse" %in% installed.packages())) {
  install.packages("optparse", repos = "http://cran.us.r-project.org")
}

# ggtranscript
if(!("ggtranscript" %in% installed.packages())) {
  devtools::install_github("dzhang32/ggtranscript")
}

# rtracklayer
if(!("rtracklayer" %in% installed.packages())) {
  BiocManager::install("rtracklayer")
}

# tidyverse
if(!("tidyverse" %in% installed.packages())) {
  install.packages("tidyverse", repos = "http://cran.us.r-project.org")
}

# biomaRt
if(!("biomaRt" %in% installed.packages())) {
  BiocManager::install("biomaRt")
}

# crayon
if(!("crayon" %in% installed.packages())) {
  install.packages("crayon", repos = "http://cran.us.r-project.org")
}

# foreach
if(!("foreach" %in% installed.packages())) {
  install.packages("foreach", repos = "http://cran.us.r-project.org")
}

# doParallel
if(!("doParallel" %in% installed.packages())) {
  install.packages("doParallel", repos = "http://cran.us.r-project.org")
}

# parallel
if(!("parallel" %in% installed.packages())) {
  install.packages("parallel", repos = "http://cran.us.r-project.org")
}

##### 1.2. Loading of packages #####
suppressPackageStartupMessages({
library(tidyverse)
library(ggtranscript)
library(rtracklayer)
library(biomaRt)
library(optparse)
library(stringr)
library(crayon)
library(foreach)
library(doParallel)
})

##### 2. ARGUMENTS #####
##### 2.1. Argument definition #####
args <- list(
  make_option(c("-g","--gtf"),
              type = "character",
              help = paste("Annotation file to use.",
                           "2 options:",
                           "\t N of e! release (will be downloaded from ensembl!",
                           "\t path to GTF (compressed or uncompressed) in local computer",
                           sep = "\n\t\t")),
  make_option(c("-r", "--region"),
              type = "character",
              help = paste("Region to be plotted. Several input options:",
                           "\t\tFILE: file=chr_column:start_column-end_column",
                           "\t\t\t regions.tsv=Chr:Start-End",
                           "\t\tCOORDINATES: chr:start-end",
                           "\t\t\t 2:976800-1476552",
                           "\t\tSORROUNDINGS: bp.ELEMENT.bp",
                           "\t\t\t 2000.FADS1.2000",
                           "\t\t\t Accepted ELEMENTs:",
                           "\t\t\t\t Position",
                           "\t\t\t\t 50.14:738900.50",
                           "\t\t\t\t Coordinates",
                           "\t\t\t\t 50.14:738900-759999.50",
                           "\t\t\t\t Gene ensembl ID",
                           "\t\t\t\t 1500.ENSSSCG00000063249.1500",
                           "\t\t\t\t Gene name",
                           "\t\t\t\t 10000.FADS1.100",
                           "\t\t\t\t Transcript ensembl ID",
                           "\t\t\t\t 250.ENSSSCT00000105192.200",
                           "\t\t\t\t Transcript name",
                           "\t\t\t\t 250.FADS2-201.200",
                           "\t\t\t\t File",
                           "\t\t\t\t 2500.regions.tsv=Chr:Start-End.20",
                           sep = "\n")),
  make_option(c("-s","--snps"),
              type = "character",
              default = NULL,
              help =paste("File where there is the SNP data (output of GWAS)",
                          sep = "\n\t\t")),
  make_option(c("-f", "--filter_column"),
              type = "character",
              default = "FDR_global",
              help =paste("COLUMN of the SNPs data to be used for:",
                          "\t Definition of the p-value tershold.",
                          "\t Coloring of the SNPs according to minimum of this COLUMN.",
                          "(Preasuambly either FDR_local or FDR_global).",
                          sep = "\n\t\t")), 
  make_option(c("-t","--transcripts"),
              action = "store_true",
              default = F,
              help =paste("OPTIONAL: Use this flag to plot transcripts",
                          "By default ONLY the canonical transcript is ploted",
                          sep = "\n\t\t")),
  make_option(c("-a","--alpha"),
              type = "double",
              default = 0.05,
              help =paste("OPTIONAL: FDR thershold (wathever FDR is used)",
                          "Default: 0.05",
                          sep = "\n\t\t")),
  make_option(c("-e", "--ensembl_uncharacterized"),
              action = "store_true",
              default = F,
              help =paste("OPTIONAL: Use this flag to plot ensembl uncategorized genes",
                          "By default they are NOT PLOTTED",
                          sep = "\n\t\t")),
  make_option(c("-n","--name"),
              type = "character",
              default = "",
              help = paste("OPTIONAL: Name of the region.",
                           "Used for plot title and output file name.",
                           "Default: Argument given to --region",
                           sep = "\n\t\t")),
  make_option(c("-S", "--size_column"),
              type = "character",
              help =paste("OPTIONAL: Column to use to customize the SIZE of the SNPs",
                          "\t Simple 1-function transfromations can be applied:",
                          "\t log(col), abs(col), log10(col), -col, as.numeric(col), as.factor(col)",
                          "\t Only function that return a same-length vector.",
                          "\t If the function return is of different size it won't work.",
                          sep = "\n\t\t")),
  make_option(c("-P", "--shape_column"),
              type = "character",
              default = NULL,
              help =paste("OPTIONAL: Column to use to customize the SHAPE of the SNPs",
                          "\t Simple 1-function transfromations can be applied:",
                          "\t log(col), abs(col), log10(col), -col",
                          "\t Only function that return a same-length vector.",
                          "\t If the function return is of different size it won't work.",
                          sep = "\n\t\t")),
  make_option(c("-V", "--vertical_lines"),
              type = "character",
              default = NULL,
              help =paste("OPTIONAL: Dot-separated list of positions (chromosome not required because) where to place vertical lines",
                          "Columns of the SNPs data can be also used.",
                          "\t Simple 1-function transfromations can be applied:",
                          " log(col), abs(col), log10(col), -col",
                          "\t Only function that return a same-length vector.",
                          "\t If the function return is of different size it won't work.",
                          sep = "\n\t\t")),
  make_option(c("-L", "--legend"),
              action = "store_true",
              default = F,
              help =paste("OPTIONAL: Use it when you desire to show the legend of the plot.",
                          sep = "\n\t\t")),
  make_option(c("-o", "--output"),
              type = "character",
              default = NULL,
              help =paste("OPTIONAL: Output file (path + file name)",
                          "By default the provided region is used",
                          sep = "\n\t\t")),
  make_option(c("--delimiter"),
              type = "character",
              default = "\t",
              help =paste("OPTIONAL: Delimiter of ALL the input data.",
                          "By default it is '\\\t'",
                          sep = "\n\t\t")),
  make_option(c("--decimal"),
              type = "character",
              default = ".",
              help =paste("OPTIONAL: Decimal of ALL the input data",
                          "By default it is '.'",
                          sep = "\n\t\t")),
  make_option(c("--threads"),
              type = "double",
              default = parallel::detectCores(logical = F),  # Only physical cores
              help =paste("OPTIONAL: Number of threads to use",
                          "Only when batch processing from regions file'",
                          sep = "\n\t\t"))
)


##### 2.2 Parsing #####
# Parse the command-line arguments
opt_parser <- OptionParser(option_list = args)
arg <- parse_args(opt_parser)

# 1. Regions
multi <- F # By default batch processing is OFF
if (grepl(pattern = "\\,", x = arg$region)) { # ,-sep batch 
  reg_str <- str_split(arg$region, pattern = "\\,")[[1]]
  multi <- T 
} else if ( grepl(pattern = "=", x = arg$region) == T & 
            grepl(pattern = "\\:r", x = arg$region) == F) {  # regions from FILE + > 1 row = batch
  multi <- T
  reg_str <- arg$region
  } else {
    reg_str <- arg$region
  }

# 3. GTF
gtf_str <- arg$gtf

# 4. Transcripts
bool_gt <- arg$transcripts

# 5. Alpha
alpha <- arg$alpha

# 6. SNP data
if (grepl(pattern = "\\,", x = arg$snps)) {
  df <- str_split(arg$snps, pattern = "\\,")[[1]]
} else {
  df <- arg$snps
}


# 7. Ensembl chanonical
ec <- arg$ensembl_uncharacterized

# 8. Y column. (filter column)
flt <- arg$filter_column

# 9. Shape 
shap <- arg$shape_column

# 11. Size 
siz <- arg$size_column

# 12. Vertical lines
verti <- if (is.null(arg$vertical_lines) == F) {str_split(arg$vertical_lines, pattern = "\\,")[[1]] }

# 13. Legend
lg <- arg$legend


# 14. Output file 
of <- NULL
if(is.null(arg$output) == F) {
  if (grepl(pattern = "\\,", x = arg$output)) {
    of <- str_split(arg$output, pattern = "\\,")[[1]] # Batch ,-separated custom names
  } else {
    of <- arg$output  # 1-region custom output file name 
  }
} 

# 15. Delimiter
dl <- arg$delimiter

# 16. Decimal
dc <- arg$decimal

# 17. Cores 
cores <- arg$threads

##### 3. FUNCTIONS #####


"coord_splitting" <- function(coord_string, # INPUT
                              numero = F,   # When the coordinates are numbers
                              coor = F) {   # When 2 positions are present: '-'
  ## This function splits the coordinates or position string.
  ## The present booleans allow to choose 1 or 2 coordinates 
  ## and to convert them to numeric or keep the column names (region from file)
  
  cat(italic(paste0("Genomic coordinates are being extracted from ", 
             coord_string, "...\n")))
  
  ## Splitting of 'chr' + 'remainder'
  split_chr <- str_split_fixed(coord_string, pattern = ":", n = 2)
  chr <- split_chr[1] # 'Chr' is saved
  
  ## Splitting the 'remainder' 
  split_coord <- str_split_fixed(split_chr[2], pattern = "-", n = 2)
  start <- split_coord[1] # 'Coordiante 1' is saved
  
  ## List of the coordinates
  coordins <- list(CHR = chr,
                   # Both position and coordinates have start but position
                   # might not have END. 
                   START = start)
  
  # When 'coor' is F it means that there is a end coordinate
  if (coor) {
    end <- split_coord[2]
    coordins <- append(coordins, list(END = end))
  }
  
  # When 'numero' is T the elements are converted to numbers because they 
  # are actual coordinates (not column names)
  if(numero) {coordins <- lapply(X = coordins, function(x) as.numeric(x))}
  
  ## The coordinates are returned
  return(coordins)
}


"extremes" <- function(string) { # A string that is: X.OBJ.X
  ## This functions extracts the values in the extremes and the object in the 
  ## middle if the regions has been defined as X bp upstream an OBJECT and Y bp
  ## downstream
  
  m <- paste0("Extracting the extremes and the object from ",
              italic(as.character(string)), "...\n")
  cat(m)
  
  splitted <- str_split_fixed(string = string, pattern = "\\.", n = 3)

  ends <- splitted[,c(1,3)]
  obj <- splitted[,2]

  obj_ends <- list(OBJ = obj, 
                   END_5 = as.numeric(ends[1]), 
                   END_3 = as.numeric(ends[2]))
  
  return(obj_ends)
}



"biomaRt_launch" <- function() {
  ## This function connects to the biomaRt servers
  cat("Preparing biomaRt. This might take some seconds...\n")
  # 2. Use the 'pig genes' dataset 
  e <- useEnsembl(biomart = "ensembl", dataset = "sscrofa_gene_ensembl",mirror = 'www')
  return(e)
}


              
"canonical_biomaRt" <- function(annot,           # 'ggtranscript-filtered annotation    
                                mart = NULL) {  # Boolean to avoid launching biomaRt connection when present
  ## This function takes a list of 'transcript_IDs' from a 'ggtranscript-filtered'
  ## annotation object (from GTF) and includes a column from biomaRt to check if
  ## they are canonical or not.     
  
  # biomaRt will only be launched within this function because it is
  #  a time-expensive task and should only be done if necessary. 
  if(is.null(mart)) {mart <- biomaRt_launch(); cat(green("BiomaRt sucessfully loaded!\n")) }

  # Return of the annotation with the extra column
  return(merge(annot,
        getBM(attributes = c("ensembl_transcript_id",
                       "transcript_is_canonical"),
        filters = c("ensembl_transcript_id"),
        values = annot$transcript_id,
        mart = mart),
        all.x = T,
        by.x = "transcript_id",
        by.y = "ensembl_transcript_id"))
}


"gtf_filter" <- function(GTF,         # INPUT gtf
                         CHR,         # chromosome
                         x_5, x_3,    # coordinates
                         y_5 = 0, y_3 = 0) {  # addition coordinates (if needed)
  ## This functions filters a 'gtf' file to select only a specific region

    GTFfilt <- GTF %>% 
      dplyr::filter(seqnames == CHR) %>%
      dplyr::filter(start  >= (x_5 - y_5)) %>%
      dplyr::filter(end <= (x_3 + y_3))

  return(GTFfilt)
}


"annotation_prep" <- function(gtf,        # INPUT 'gtf'
                              trans = F,  # Use of individual transcripts
                              e = F,      # Use of e! uncharacterized
                              mart = NULL) {    
  ## This function takes a gtf file and gets it ready to use by 'ggtranscript'
  ## Here is where I prepare the data to trick 'ggtranscript'
  cat("Preparing the annotation to be plotted...\n")
  
  if(trans) {
    if(e) {    # e! uncharacterized + standard TRANSCRIPTS
      temp1 <- gtf %>%
        mutate(new = -1*as.numeric(as.factor(transcript_id)))
      } else { # ONLY standard TRANSCIPTS
      temp1 <- gtf %>% 
        mutate(new = -1*as.numeric(as.factor(transcript_name)))
      }
    } else { 
    if(e) {  # e! uncharacterized + standard GENES
      temp1 <- gtf %>%  
        mutate(new = -1*as.numeric(as.factor(gene_id)))
    } else { # ONLY standard GENES
      temp1 <- gtf %>%  
        mutate(new = -1*as.numeric(as.factor(gene_name)))
      }
    } 
  
  ## Filtering required by 'ggtranscript'
  temp2 <- temp1 %>% dplyr::select(
      seqnames,
      start,
      end,
      strand,
      type,
      new,
      gene_id,
      gene_name,
      transcript_id,
      transcript_name,
      transcript_biotype
    )
  
  ## Filtering required by 'ggtranscript'
    exons <- temp2 %>%
    dplyr::filter(type == "exon")
  
  ## When we want to plot individual transcripts we also want to diferentiate
  ## the CDS from the UTR regions. 
  if(trans) {  
    cds <- temp2 %>%
      dplyr::filter(type == "CDS") # Getting the CDS data (as 'ggtranscript')
    # Here the use of a list as the return allows to have or not the 'cds' element 
    # (like in the coordinates, where it allowed the dynamical addition of a third element or not).
    return(list(EXONS = exons, CDS = cds))
  } else { ## RECURSION JEJE: Because this function needs the prepared GTF we run itself over the
           ## INPUT gtf, then gather the output and add wheter the transcript is canonical or not.
           ## There are 2 options because we can use e! + standard genes or just standard. 
    if(e) {temp3 <- canonical_biomaRt(annotation_prep(gtf, trans = T, e = T)$EXONS, 
                                      mart = mart)} # This 'mart' is for when the script runs in parallel 
    else {temp3 <- canonical_biomaRt(annotation_prep(gtf, trans = T)$EXONS,
                                     mart = mart)} # This 'mart' is for when the script runs in parallel 
    
    # Then the exons data is filtered by being canonical or not
    cano <- temp3 %>%
      dplyr::filter(transcript_is_canonical == 1)
    
    # And again, the flexibility of a list is used to set the canonical-filtered 
    # data as the EXONS and the CDS data slot will be empty
    return(list(EXONS = cano, CDS = NULL))
  }
}


"snps_prep" <- function(snps_df, CHR, x_5, x_3, y_5 = 0, y_3 = 0, col, a) {
  ## This function simply filters de SNPs data. It uses both coordinates and
  ## FDR threshold. 
  
  cat("Preparing the SNPs data to be plotted...\n")
  filt_df <- snps_df %>%
    ## HARD CODING COLUMMNS !!!!
    ## MUST INCLUDE IN DOCUMENTATION
    dplyr::filter(Chr == as.numeric(CHR)) %>%
    dplyr::filter(Pos  >= (x_5 - y_5)) %>%
    dplyr::filter(Pos <= (x_3 + y_3))  # %>%
  # dplyr::filter(get(col) < a)) # Struggled until realized the need of get}
  return(filt_df)
}


"base_annotation_plot" <- function(EXONS,         # The filtered GTF is mandatory
                                   CDS = NULL) {  # CDS is null when genes
  ## The base annotation plot 'ggtranscript'-like. 
  cat("Plotting the annotated genomic features...\n")
  base_annot <- EXONS %>%
    ggplot(aes(
      # The 'ggtranscript' package requires there 3 aesthetics
      xstart = start, 
      xend = end,
      #F DANGER!!!!!
      y = new
    )) +
    ## This function plots the introns 
    geom_intron( 
      # Also 'to_intron' draws the introns
      data = to_intron(EXONS, "new"), 
      aes(strand = strand, color = strand),
      #F This is set to a very high value to show ANY arrow 
      arrow.min.intron.length = 10000000000
    ) +
    ## This range is to paint the exons 
    geom_range(aes(fill = strand, color = strand), 
               size = 0.2, 
               # Teh value of alpha varies between genes and transcripts
               alpha= ifelse(is.null(CDS), 1, 0.5)) 
  
  ## This code is only executed when transcript plotting is selected
  if(is.null(CDS) == F) {
    base_annot <- base_annot + 
      ## This range is to paint the UTR's differently from the CDS
      geom_range(data = CDS, aes(color = strand, fill = strand))
  }
  
  return(base_annot)
}

"add_SNPs_plot" <- function(SNPS,                # SNPs data set
                            plot,                # Base annotation
                            col,                 # Either FDR column
                            alp = 0.05,                    # FDR alpha
                            size_col = NULL,     # Column to give size
                            shape_col = NULL) {  # Column to give shape
  
  ## This function adds the SNP data to the existing 'base annotation' plot
  cat("Including the SNP data to the base annotation...\n")
  
  plot2 <- plot + geom_point(data = SNPS, #F New 'data': SNPs data results
                             mapping = aes(x = Pos, ##F X is 'Pos' (to have a shared 0-axis)
                                           #F Application of -log10 to have positive values
                                           y = -log10(p_val),
                                           # Custom
                                           size = eval(parse(text = size_col)),
                                           # Custom
                                           shape = eval(parse(text = shape_col))),
                             
                             #F Aesthetics are not inherited because they do not match 
                             inherit.aes = F,
                             #F Color added according to minimal FDR
                             color = ifelse(SNPS[,col] == min(SNPS[,col]),
                                            "#6f9969", ifelse(SNPS[,col] < alp, "#c88a2c", "#BEBEBE"))) + 
    # Custom scale to avoid huge points
    scale_size_continuous(range = c(0.05,0.65)) + 
    # Legend labels are given but by default the legend is omitted. 
    labs(size = size_col,
         shape = shape_col)
  
  return(plot2)
}


"plot_embellishment" <- function(plot,                 # Previous plot 
                                 EXONS,                # EXONS data set 
                                 SNPS,                 # SNPs data set
                                 chr,                  # chromosome
                                 y_col,                # FDR to use for threshold   
                                 x_5,                  # 5' end 
                                 x_3,                  # 3' end
                                 e_5 = NULL,           # 5' line
                                 e_3 = NULL,           # 3' line
                                 y_5 = NULL,           # Addition to object in 5'        
                                 y_3 = NULL,           # Addition to object in 3'
                                 vec_h_coords = NULL,  # Coordinates for vertical lines
                                 legend = F,           # Printing legend
                                 trans = F,            # Using transcripts
                                 alpha = 0.05,         # Alpha thereshold
                                 e = F,
                                 title = NULL,
                                 subtitle = NULL) {
  ## This functions makes the plot pretty 
  cat("Finishing the plot...\n")
  
  # Setting the default ends when no extremes are added
  if(is.null(y_5)) {x_5 <- min(SNPS$Pos)}
  if(is.null(y_3)) {x_3 <- max(SNPS$Pos)}
  
  ## ChatGPT solution for nice ticks
    if(is.null(y_5) & is.null(y_3) ) {
    d <- x_3 - x_5
    a <- x_5
    b <- x_3
  } else {
    d <- (x_3 + y_3) - (x_5 - y_5) 
    a <- (x_5 - y_5)
    b <- (x_3 + y_3)
  }
  
  # The number of ticks is hard-coded to be 25 (whatever the region size)
  step <- d / 25 
  int_step <- 10^round(log10(step))

  ## Use of either e! ID or name when using:
  if (trans) {
    if (e) {  # Uncharacterized + standard transcripts
      ife <- ifelse(is.na(EXONS$gene_name), 
                    EXONS$transcript_id,
                    EXONS$transcript_name)[order(EXONS$gene_name)]
      ex <- EXONS %>%
        mutate(y_ticks = ife)
    } else {  # Standard transcripts
      ex <- EXONS %>%
        mutate(y_ticks = transcript_name)
    }
  } else {
    if(e) {  # Uncharacterized + standard genes
      ife <- ifelse(is.na(EXONS$gene_name), 
                    EXONS$gene_id,
                    EXONS$gene_name)[order(EXONS$gene_name)]
      ex <- EXONS %>%
        dplyr::mutate(y_ticks = ife)
    } else { # Standard genes
      ex <- EXONS %>%
        dplyr::mutate(y_ticks = gene_name)
    }
  }

  EXONS <- dplyr::arrange(ex, desc(new))

  ## X-Ticks: Different when you want to plot coords form a file 
  x1 <- NULL
  if(is.null(vec_h_coords) == F) {
    if(vec_h_coords[1] %in% names(SNPS)) { # If it is a column 
      vec_h_coords <- paste0("SNPS$", 
                             vec_h_coords[1])
      # The ticks are the values of the column
      x1 <- eval(parse(text = vec_h_coords))  
    } else {
      # When it is not a column the ticks are the values on itself
      vec_h_coords <-as.numeric(vec_h_coords)
      x1 <- vec_h_coords
    }
  } 
  
  # Default ChatGPT-assisted ticks
  x2 <- seq.int(from = a, to = b, by = int_step)
  if(is.null(x1) == F) {
    x_ticks <- c(x2,x1)
  } else {
    x_ticks <-  x2
  } 
  
  # Filtering the SNPs data set by alpha 
  SNPS_sig <- SNPS[SNPS[,y_col] < alpha,] 
  thr <- SNPS_sig$p_val[SNPS_sig[,y_col] == max(SNPS_sig[,y_col])]
  thr <- thr[length(thr)]
  
    return(plot + 
    ## Interception where the first (5' )SNP is (without 0.5 Mb extension) 
    geom_vline(xintercept = e_5, color = "#808fe1", linetype = "dotted") +
    ## Interception where the last (5') SNP is (without 0.5 Mb extension) 
    geom_vline(xintercept = e_3, color = "#808fe1", linetype = "dotted") +
      
    ## Addition of horizontal lines where the use pleases  
    geom_vline(xintercept = eval(parse(text = vec_h_coords)),
               # Color is different because they are not default 
               color = "#454a74", linetype = "dotted") +
    
    ## FDR thershold    
    geom_hline(yintercept = -log10( # -log10 to match the plot scale 
      #F Using the 'p_val' that has a 'global_FDR' equal to the maximum (below 0.05)
      thr),
      linetype = "longdash", color = "#811e18", alpha = 0.75, linewidth = 0.5) +
    geom_hline(yintercept = 0, alpha = 0.75) +
    scale_y_continuous(breaks = c( ##F Vector mixes the 2 parts
      
    #F First I do the positive part from 0 to maximum -log10(pV) by 5 incr.
      seq(0, max(-log10(SNPS$p_val)), by = 5),
      #F Then the same conversion was performed to have the same order of ticks
      EXONS$new), #,
    labels = c(as.character(seq(0, max(-log10(SNPS$p_val)), by = 5)),
                 ##F Apparently supplying the REAL 'name column' puts the genes
                 ##F in the correct order!!
                 EXONS$y_ticks)) +
    scale_x_continuous(breaks = x_ticks) + 
    scale_color_manual(values = c("#6f9969", "#454a74")) +
    scale_fill_manual(values = c("#6f9969", "#454a74")) +
      
    # The y-axis label reflects what is being plotted
    ylab(paste0("Annotated ", ifelse(trans == T, 
                                     ifelse(e == T, 
                                            "transcripts (named & uncharacterized) ",
                                            "transcripts "),
                                     ifelse(e == T,
                                            "genes (named & uncharacterized) ",
                                            "genes ")), 
                                     " // -log10(p_value)")) +
      xlab(paste("Genomic position in chromosome", chr)) +
      labs(title = title,
           subtitle = subtitle) +
      theme_bw() +
      theme(plot.title =  element_text(size = 10),
            plot.subtitle = element_text(size = 8),
            axis.text.y = element_text(size = 4),
            axis.text.x = element_text(size = 5, angle =  90),
            # The presence of the legend is choosen by the user
            legend.position = ifelse(legend, "bottom", "none"))
    )
  

}


"region_extracter" <- function(regSTR, GTF, parallel = F) {
  ## This function serves the propouse of extracting:
  ## - The genomic coordinates (1 or 2)
  ## - The extremes (if present)
  ## - GTF2 to mark the ends of the genomic object
  ## - obj boolean to remember that an object is being used 
  ## All this information will be extracted (or set to NULL) whatever is the syntax 
  ## of region that is provided. 
  
  if(grepl("^[0-9]+\\.", regSTR)) {
    ##### 1 Defined by X.OBJECT.X #####

    ## Extraction of the extremes
    EXTREMES <- extremes(regSTR) 
    
    ###### 1.2. When the object is genomic coordinates #####
    ## Extraction of the coordinates
    if(grepl("\\:", regSTR)) {

      if (grepl("\\-", regSTR)) { 
        # 2-coordinates
        COORD <- coord_splitting(EXTREMES$OBJ[1], numero = T, coor = T)
      } else { 
        # 1 coordinate
        COORD <- coord_splitting(EXTREMES$OBJ[1], numero = T) # coor = F
      } 
      
      ## Filtering the GTF
      # CHR + Start
      if(is.null(COORD$END[1])) {
        DATA <- gtf_filter(GTF = GTF,
                           CHR = COORD$CHR[1],
                           x_5 = COORD$START[1],
                           x_3 = COORD$START[1],
                           y_5 = EXTREMES$END_5[1],
                           y_3 = EXTREMES$END_3[1]) 
      } else { # CHR + Start + End 
        DATA <- gtf_filter(GTF = GTF,
                           CHR = COORD$CHR[1],
                           x_5 = COORD$START[1],
                           x_3 = COORD$END[1],
                           y_5 = EXTREMES$END_5[1],
                           y_3 = EXTREMES$END_3[1])
      }
      
      # Objects elements set to NULl to ensure return consistency
      GTF2 <- NULL
      OBJ <- F
      
      ###### 1.3. When the object needs to be extracted of GTF #####
    } else { 

      if (grepl("^ENSSSCG", EXTREMES$OBJ)) {
        GTF2 <- GTF %>% dplyr::filter(gene_id == EXTREMES$OBJ)
        OBJ <- T
        # print("gene.id")
      } else if (grepl("^[1-9A-Z]+$", EXTREMES$OBJ) & str_count(EXTREMES$OBJ, pattern = ":") == 0) {
        GTF2 <- GTF %>% dplyr::filter(gene_name == EXTREMES$OBJ)
        OBJ <- T
        # print("gene")
      } else if (grepl("^ENSSSCT", EXTREMES$OBJ)) {
        GTF2 <- GTF %>% dplyr::filter(transcript_id == EXTREMES$OBJ)
        OBJ <- T
        # print("trans.id")
      } else if (grepl("^[1-9A-Z]+-[0-9]+$", EXTREMES$OBJ) & str_count(EXTREMES$OBJ, pattern = ":") == 0) {
        GTF2 <- GTF %>% dplyr::filter(transcript_name == EXTREMES$OBJ)
        OBJ <- T
        # print("trans")
      }
      
      ## Filtering the GTF
      DATA <- gtf_filter(GTF = GTF,
                         CHR = GTF2$seqnames[1],
                         x_5 = min(GTF2$start),
                         x_3 = max(GTF2$end),
                         y_5 = EXTREMES$END_5[1],
                         y_3 = EXTREMES$END_3[1])
      ## Extracting the coordinates
      COORD <- list(CHR = DATA$seqnames[1],
                     START = min(DATA$start),
                     END = max(DATA$end))
      
    } 
    

    ###### 1.4. Defined by File + COLUMNS #####
  } else if( grepl("=", regSTR) & parallel == F ) {
    # 1-region must have the row number
    if( grepl(pattern = "\\:r", x = regSTR) ) {
      # Gathering both FILE=Chr col:Start Col-End col and Row Number
      splitted_w_row <- str_split_fixed(string = regSTR, pattern = "\\:r", n = 2)
      rowX <- splitted_w_row[,2]
      reg_string <- splitted_w_row[,1]
      
      # 'file_of_region' will extract the values of the coordinates from row X
      return(file_of_regions(regSTR = regSTR, reg_no_row = reg_string,
                             rowX = rowX, GTF = GTF))
      
    }
    ###### 1.5. Defined by coordinates ######
  } else {
    
    if(grepl(":", regSTR) & grepl("-", regSTR)) {
      # Geting the values from the string 
      COORD <- coord_splitting(regSTR, numero = T, coor = T)
      
      # Only coordinates and nothing related to the object: EXTREMES, GTF2 and OBJ
      DATA <- gtf_filter(GTF = GTF,
                         CHR = COORD$CHR,
                         x_5 = COORD$START,
                         x_3 = COORD$END)
      EXTREMES <- NULL
      GTF2 <- NULL
      OBJ <- F
    }
  }
  ## SAME RETURN IN ALL CASES
  cat("GTF sucessfully filtered!\n")
  return(list(coords = COORD, # List that contains:
                                  # CHR
                                  # START
                                  # (END)
              ext = EXTREMES, # List that contains:
                                  # (EXT_5)
                                  # (EXT_3)
              data = DATA,    # Filtered GTF
              gtf2 = GTF2,    # (GTF with object coordinates)
              obj = OBJ))     # (Boolean to know if object or not)
}

"file_of_regions" <- function(regSTR,           # FILE=CHR:STAR-END columns 
                              GTF,              # GTF
                              reg_no_row = "",  # CHR:START-END columns
                              rowX = NULL) {    # Row number (1-region)
  ## This function uses a file-columns string: FILE=CHR:START-END
  ## and returns either the file data or the output that 'region_extracter'
  ## would return 
  
  # Extraction of just the filer from the string 
  reg_split_file <- str_split_fixed(string = regSTR,
                                    pattern = "[=]",
                                    n = 2)
  reg_file <- reg_split_file[1]
  cat(paste0("Region(s) will be extracted from file ", italic(reg_file), "\n"))
  
  # Extraction of just the coordinate columns from the string 
  reg_only <- str_split_fixed(string = reg_no_row,
                                   pattern = "[=]",
                                   n = 2)[,2]

  
  ## Use of the 'coord_splitting' function to get the column names as a list. 
  # The input is 'reg_only' which is just CHR:START-END columns. 
  COORD <- coord_splitting(reg_only, numero = F, coor = T)

  ## Loading the region DATA file
  file <- read.csv(reg_file,
                   header = T, sep = dl, dec = dc)
  
  names <- file[,1] # Region names are saved because they are needed in the
                    # parallel batch processing case
  ## Data frame with the phenotype name and the coordinates columns. 
  reg_data <- cbind(names,
                    file[,c(COORD$CHR,
                            COORD$START,
                            COORD$END)])
  
  ## When row is provided subset of only this row (1-region) 
  if (is.null(rowX) == F) {reg_data <- reg_data[rowX,]}
  
  # Simple checkpoint 
  if (nrow(reg_data) > 0) {cat(green("Region(s) file sucessfully loaded!\n"))} 
  
  ## When considering 1-region:
  if (nrow(reg_data) == 1) {
    ## The string region is re-defined using the values from the lodaded data
    reg <- paste0(reg_data[,2], ":", reg_data[,3], "-", reg_data[,4])
    # The function 'coord_splitting' gathers the actual coordinate values
    COORD <- coord_splitting(reg, numero = T, coor = T)

    
    return(list(coords = COORD, 
                ext = NULL,  # No extremes here (#I)
                data = gtf_filter(GTF = GTF,
                                  CHR = COORD$CHR,
                                  x_5 = COORD$START,
                                  x_3 = COORD$END),
                gtf2 = NULL,
                obj = F ))
    # Since in all the other cases of 1-region the coordinates are obtained via
    # 'region_extracter' the output of this function mimics the output of that 
    # function (a list of same name and content objects)
    return(list(coords = COORD,
                ext = NULL, # No extremes here (#I)
                # Data is the gtf filtered to be only the selected region. 
                data = gtf_filter(GTF = GTF,
                                  CHR = COORD$CHR,
                                  x_5 = COORD$START,
                                  x_3 = COORD$END),
                gtf2 = NULL, # Only when OBJECT  used 
                obj = F))    # Only when OBJECT used 
  } else { ## When N-regions case:
    # The data file is returned as the regions will need to be extracted 
    # one-by-one in the N-regions parallel loop 
    return(reg_data)
  }
  
}

"file_OR_dir" <- function(string,        # What user gives to '-s' (SNP data file)
                          obj = NULL) {  # For 'ls' if it is a directory
  ## This function takes the string and check whether it is a file or a directory
  ## If it is a file it returns the string itself (the user gave the file)
  ## If it is a directory the 'obj' is searched in the directory 
  if ( file.info(string)$isdir[1] ) {
    file <- list.files(path = string, pattern = obj, full.names = T)
    if( length(file) == 1 ) {
      # print(file)
      return(file[1]) 
    }
  } else { 
    # This is the default when using parallel N-regions and you provide the list 
    # of files 
    # print(string)
    return(string)
  }

}






"wrap" <- function(META_LIST) {  # Input: 1 meta list with all the provided
  ## Function that wraps all the code that can be looped in the case of generating
  ## multiple plots with a single execution (reducing the overhead time caused by 
  ## re-loading the gtf, the data and so on)
  
  # If 'ext' is an individual object (list) it is easier to handle for me
  if( is.null(META_LIST$ext) == F ) { ext <- META_LIST$ext } 

  # Messages
  cat("The coordinates are:\n")
  cat(paste0("Chromosome: ", META_LIST$coords$CHR, "\n"))
  cat(paste0("Start: ",META_LIST$coords$START, "\n"))
  cat(paste0("End: ",META_LIST$coords$END, "\n"))
  
  if(exists("ext")) { # Extra messages when extremes are added 
    cat(italic("Keep in mind that extra bp will be included in either extrem of the coordinates:\n"))
    cat(paste0("Start: ", (META_LIST$coords$START - ext$END_3), "\n"))
    cat(paste0("End: ", (META_LIST$coords$END + ext$END_5), "\n"))
    
  }
  
  ######## 1. Preparing the annotation ######## 
  annot <- annotation_prep(gtf = META_LIST$data, 
                           trans = META_LIST$bool_gt, 
                           e = META_LIST$ec,
                           mart = META_LIST$mart)
  
  # If the number of rows was 0 the script would fail 
  if(nrow(annot$EXONS) == 0) {
    cat(error(paste0("The region is too small!! No transcripts found in it.")))
    quit(1)
  } else {
    # Confirmation that previous function functioned
    cat(green("Annotation succesfully prepared!\n"))
  }

  
  ######## 2. Loading the SNP data  ######## 
  if(is.character(META_LIST$df) ) {
    cat(paste0("Loading the SNP data from ", italic(META_LIST$df), "...\n"))
    DF <- read.csv(META_LIST$df, header = T, sep = META_LIST$dl, dec = META_LIST$dc)
  }

  ######## 3. Filtering SNP data using 'snps_prep' ######## 
  df_ready <- snps_prep(snps_df = DF, 
                        CHR = as.numeric(META_LIST$coords$CHR[1]),  # Ensure that it is numeric
                        x_5 = META_LIST$coords$START[1], 
                        # When there is no 'END' coordinate the x_3 position is the same as x_5
                        x_3 = ifelse(is.null(META_LIST$coords$END[1]), 
                                     META_LIST$coords$START[1], 
                                     META_LIST$coords$END[1]),
                        # Extremes are added only when present
                        y_5 = ifelse(exists("ext"), ext$END_5[1], 0), 
                        y_3 = ifelse(exists("ext"), ext$END_3[1], 0),
                        col = META_LIST$flt,  # This is the FDR column (column that filters p-values)
                        a = as.numeric(META_LIST$alpha))  # FDR threshold

  # Same strategy than in the annotation loading
  if(nrow(df_ready) == 0) {
    cat(error(paste0("NO SNPs in the current region are present in", italic(df))))
              quit(status = 1)
  } else {
    cat(green("SNP data succesfully loaded!\n"))
  }
  
  ######## 4. Generation of the plot name  ######## 
  subtitle_L <- ""
  if (exists("ext")) {
    #### 4.1 When the region is defined by object + extremes ####
    name <- ext$OBJ[1] # The core elemnt of the name is the object
    subtitle_L <- paste0("From -", ext$END_5[1], 
                         " (", (META_LIST$coords$START[1] - META_LIST$ext$END_5[1]), 
                         ") to +",
                         ext$END_3[1], " (", 
                         ifelse(is.null(META_LIST$coords$END[1]),
                                META_LIST$coords$START[1],
                                META_LIST$coords$END[1]) +
                           META_LIST$ext$END_3[1], ").")
    #### 4.2. When the region is defined by coordinates (without extremes) ####
  } else if( META_LIST$file == F ) {  
    name <- reg_str[1] # For 1-region the string itself is the title 
  } else {
    # In the case that N-regions are processed the coordinates are used
    name <- paste0(reg_str[META_LIST$iterator,2], ":",
                   reg_str[META_LIST$iterator,3], "-", 
                   reg_str[META_LIST$iterator,4])
  }
  
  ## The subtitle always includes the N of SNps and if extremes are added the
  ## region that is being plotted
  subtitle_R <- paste0(nrow(df_ready), " SNPs.")
  subtitle <- paste(subtitle_L, subtitle_R)
  
  ######## 5. Preparing the output file ########
  next_bl <- F # Boolean used when both of is NULL and parallel N-regions are
               # being processed
  ## No output file provided
  if(is.null(META_LIST$of)) { 
    # Here the :/- and whatever are replaced by _ + extension added 
    META_LIST$of <- paste0(gsub(pattern = "[[:punct:]]", 
                                replacement = "_", 
                                x = META_LIST$reg_str),
                           ".jpg")
    
    # 1-region we stop here, N-regions this needs further modifications
    next_bl <- ifelse(META_LIST$iterator >  0, T, F)
    
  }

  ## N-regions
  if( META_LIST$iterator > 0 ) { 
    # If extension was present it gets removed because the iterator N will be added
    META_LIST$of <- paste0(gsub(pattern = "\\_jpg", 
                                replacement = "",
                                # Like before (: and -) to "_"
                                x = gsub(pattern = "[[:punct:]]", 
                                         replacement = "_", 
                                         # If N-reg need to add to '$of'
                                         x = ifelse(next_bl,
                                                    META_LIST$of,
                                                    # else: check if '$of' is set
                                                    # If set only add _iterator
                                                    # If not: use the region 
                                                    ifelse(is.null(META_LIST$of) == T,
                                                           # 1-region or N-regions
                                                           # Use the [iter] accordingly 
                                                           ifelse(length(reg_str) == 1,
                                                                  META_LIST$reg_str, 
                                                                  META_LIST$reg_str[META_LIST$iterator],
                                                                  META_LIST$of
                                                                  )))))
                           , "_", as.character(META_LIST$iterator), ".jpg")
  }
  
  cat(paste0("Output file: ", italic(META_LIST$of), "\n"))
  
  ######## 6. Creation of the plot ######## 
  ggsave(plot = plot_embellishment(plot = add_SNPs_plot(plot = base_annotation_plot(EXONS = annot$EXONS, # Exons
                                                                                    CDS = annot$CDS),    # CDS (if not present will be NULL)
                                                        ## Argumnets of 'add_SNPs_plot'
                                                        SNPS = df_ready, # filtered SNPs
                                                        col = META_LIST$flt, # Column to filter FDR (default global)
                                                        alp = META_LIST$alpha,  # Alpha threshold
                                                        size_col = META_LIST$siz,  # use-defined transf(col) to modify size
                                                        shape_col = META_LIST$shap), # user-defined transf(col) to modify shape
                                   EXONS = annot$EXONS, # filtered exons
                                   SNPS = df_ready, # filtered SNPs
                                   chr = META_LIST$coords$CHR[1], # Chromosome 
                                   y_col = META_LIST$flt, # Column to filter FDR (default global)
                                   alpha = META_LIST$alpha, # FDR thershold value
                                   x_5 = META_LIST$coords$START[1], # Starts
                                   # x_3 is only different form x_5 if END is present in coords.
                                   x_3 = ifelse(is.null(META_LIST$coords$END[1]),
                                                META_LIST$coords$START[1],
                                                META_LIST$coords$END[1]),
                                   # Object limits are only added if the coordinates have an object 
                                   e_5 = ifelse(META_LIST$obj, min(META_LIST$gtf2$start), 
                                                META_LIST$coords$START[1]),
                                   e_3 = ifelse(META_LIST$obj, max(META_LIST$gtf2$end), 
                                                ifelse(is.null(META_LIST$coords$END), 
                                                       META_LIST$coords$START[1],
                                                       META_LIST$coords$END[1])),
                                   # Extremes only added if defined
                                   y_5 = ifelse(exists("ext"),ext$END_5[1],0),
                                   y_3 = ifelse(exists("ext"),ext$END_3[1],0),
                                   vec_h_coords = META_LIST$verti,  # user-defined vertical coordinates
                                   legend = META_LIST$lg,           # boolean to toggle or not legend
                                   trans = META_LIST$bool_gt,       # boolean to choose either canonical or all transcripts
                                   e = META_LIST$ec,                # boolean for ensembl uncharacterized
                                   title = name,                    # name of the region
                                   subtitle = subtitle),            # subtitle of the region
         filename = META_LIST$of, 
         width = 14, height = 7) 
}

#### MAIN ####

# Custom print formats 
error <- red $ bold
warnings <- yellow $ bold $ italic

suppressWarnings({ # No warnings
#### 1. LOADING GTF ####
if(grepl("^[0-9]+$", gtf_str)) { # ensembl! Release number is required
  ###### 1.1. From ensemble web servers ######
  gtf_path <- file.path(tempdir(), # Copy from 'ggtranscript' tutorial
                        paste0("Sus_scrofa.Sscrofa11.1.", 
                               gtf_str, ".gtf.gz"))
  cat("Downloading the GTF annotation file from ensembl servers\n")
  download.file(paste0("https://ftp.ensembl.org/pub/release-", gtf_str, "/gtf/sus_scrofa/",
                       "Sus_scrofa.Sscrofa11.1.", gtf_str, ".gtf.gz"),
                destfile = gtf_path)
} else {
  ###### 1.2. From a local file ######
  cat(paste0("Loading the gtf annotation from file: ", italic(gtf_str), "\n"))
  gtf_path <- gtf_str
}

# Actual load of the GTF in R
gtf <- rtracklayer::import(gtf_path)
gtf <- gtf %>% dplyr::as_tibble()
cat(paste0(green("Annotation data sucessfully loaded!\n")))
cat("\n")


# Here is where all the functions are executed. 
# In order to allow both '1-region-per-execution' and 
# 'n-regions-per-execution' (in parallel and loading the data only once).

obj <- F # 'obj' is set to F because it is mandatory to have it 

###### 2. Definition of the meta-list of arguments ##### 
list_of_args <- list(reg_str = reg_str,
     bool_gt = bool_gt,
     ec = ec,
     df = df,
     flt = flt,
     alpha = alpha,
     siz = siz,
     shap = shap,
     verti = verti,
     lg = lg,
     of = of,
     dl = dl,
     dc = dc,
     # 'mart' is reseverd for when a batch of regions is processed hwere it is
     # loaded before entering to the 'wrap()' function. 
     mart = NULL,  
     # 'iterator' is also reserved for the batch processing to keep track of the
     # parallel loop
     iterator = 0, 
     # 'file' is used for batch processing to defientiate from ,-separated 
     # list of regions or a file containing multiple regions. 
     file = F)

##### 3. REGION #####
###### 3.1 >1 region ######
if (multi) {
  cat(bgYellow("Starting the batch processing...\n"))
  
  ## When the list of output file names is custom it must match the
  ## ,-separated list of regions
  if((is.null(of) == F & class(reg_str) != "data.frame")
     &(length(of) != length(reg_str))) {
    cat(error(paste(paste0("The number of regions (",
                           length(reg_str),
                           ") does not match the number of output file names (", 
                           length(of), ")."),
                    "If you are processing many regions you can:",
                    "\t - Provide a list of output file names",
                    "\t - Leave the output file names argument empty (automatic generation)\n", 
                    sep = "\n")))
    quit(1)
  }

  ## When the number of regions does not match the number of SNPs data files
  ## we get a warning. 
  if (length(df) != length(reg_str)) {
    cat(warnings(paste0("You are supplying less SNPs data files (", length(df), 
                        ") than regions (", length(reg_str), "). Be careful!\n",
                        "All the regions that you desire to plot should have a companion SNP data file\n",
                        "In the case that you are providing a regions file ensure that the SNP data is repeated as many times as regions for this phenotype\n",
                        "Or provide just the directory\n")))
  } 
   
  ## biomaRt is launched just if necessary: plotting canonical transcripts. 
  if (bool_gt == F) {list_of_args$mart <- biomaRt_launch(); cat(green("BiomaRt sucessfully loaded!\n"))}

  ## If the multi-regions come from a file
  # Had to exclude the situation where regions are ,-separated
  if( length(reg_str) == 1 ) {
   if( grepl(pattern = "[=]", x = reg_str) ) {
      reg_str <- file_of_regions(regSTR = reg_str, 
                                 reg_no_row = reg_str, # Same because no row info
                                 GTF = gtf)
      # Save the region names for searching the SNP data files and giving output name
      reg_names <- reg_str[,1] 
      cat(green("File of regions succesfully lodaded!\n"))
      }
  }  

  # The 'end' of the 'foreach' loop is variable depending on
  # if the multi-regions come from a file or a ,-separated list. 
  end <- ifelse(class(reg_str) == "data.frame", 
                nrow(reg_str),    # DF = Number of rows
                length(reg_str))  # Vector = Length of the list 
  
  ## Cores for the parallel execution (when regions come from file)
  # Registering the cluster to be used by %dopar%
  doParallel::registerDoParallel(cores = cores)

  ## PARALLEL PROCESSMENT OF THE REGIONS 
  foreach(i=1:end, .final = function(x) NULL, 
          .packages = c("tidyverse",
                        "ggtranscript",
                        "rtracklayer",
                        "biomaRt",
                        "optparse",
                        "stringr",
                        "crayon",
                        "foreach",
                        "doParallel")) %dopar% { # .final so no print 
    
    
    ## Special processing when the multi-regions are from a file
    if(class(reg_str) == "data.frame") {
      list_of_args$file <- T # Set the corresponding Boolean to T
      
      # Re-generation of the 'region' to the corresponding syntax
      # Had to be careful as reg_str DF also had region names
      reg <- paste0(reg_str[i,2], ":", reg_str[i,3], "-", reg_str[i,4])
      
      # Using this same 'region' as the name of the output file
      list_of_args$reg_str <- reg
      
      # list_of_args$of <- NULL  # Will require further modifications.
      
      # Using the first element of the region name column to look for it in the provided dir
      to_regex <- str_split_fixed(string = reg_names[i], pattern = "_", n = 2)[1,]
    } else {
      # The i-th element of the vector is the region (in any style accepted)
      list_of_args$reg_str <- reg_str[i]
      reg <- reg_str[i]
      to_regex <- "" # This is for 'file_OR_dir'
    }

    # Extraction of the basic elements of the plot:
      # DATA (region delimited GTF)
      # COORD (list of coordinates) 
      # EXTREMES (only in ,-separated regions)
      # GTF2 (only in ,-separated regions)
      # OBJ (only used in ,-separated regions)
    meta_object <- region_extracter(reg, 
                                    GTF = gtf,
                                    parallel = multi)
    
    ## Different treatment of SNP data depending in the number of provided files.
    if(length(df) > 1) {list_of_args$df <- df[i]
    } else {
      list_of_args$df <- df
    }
    
    ## Iterating the output file name 
    if(is.null(of) == F & length(of) > 1) {
        list_of_args$of <- of[i] 
    } else {
      list_of_args$of <- NULL
    }
    
    ## Automatic gathering of the file when N-regions come from file
    list_of_args$df <- file_OR_dir(list_of_args$df, obj = to_regex)

    # Iterator used inside of 'wrap'
    list_of_args$iterator <- i
    
    # Full meta-list
    input <- c(meta_object, list_of_args)
    
    ## Generation of the plot 
    wrap(input)
    cat(green("Plot successfully generated!\n"))
  }
  
  ###### 3.2 1 region ######
} else {
  # Extraction of the coordinates + GTF filtering 
  meta_object <- region_extracter(reg_str, GTF = gtf, parallel = multi)
  
  ##  List of needed args for the 'wrap' function:
  input <- c(meta_object, list_of_args)
  
  ## Generation of the plot 
  wrap(input)
  cat(green("Plot successfully generated!\n"))
  
}

})



  

