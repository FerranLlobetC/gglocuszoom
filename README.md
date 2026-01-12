# ***GENOMIC LANDSCAPE PLOTER*** {#top}

*INDEX*

-   [INTRODUCTION](#intro)
-   [CONFIGURATION](#config)
    -   [Package management](#conf.packages)
    -   [Running the script in windows](#conf.windows)
    -   [Running the script in linux](#conf.linux)
-   [ESSENTIAL ARGUMENTS](#essential)
    -   [GTF Annotation data](#essential.gtf)
        -   [Download it from ensembl!](#essential.gtf.down)
        -   [Local file](#essential.gtf.local)
    -   [Region](#essential.region)
        -   [Coordinates](#essential.region.coords)
        -   [Surrounding base-pairs to an element](#essential.region.element)
            -   [Coordinates as the element](#essential.region.element.coordinates)
            -   [Gene as the element](#essential.region.element.gene)
            -   [Transcript as the element](#essential.region.element.transcript)
    -   [SNPs data](#essential.snps)
-   [CUSTOMIZATION ARGUMENTS](#custom)
    -   [Filter column](#custom.filter_column)
    -   [Transcripts](#custom.transcripts)
    -   [Alpha](#custom.alpha)
    -   [Ensembl! uncharacterized](#custom.ensembl)
    -   [Name of the region](#custom.name)
    -   [Size of the SNPs points](#custom.size)
    -   [Shape of the SNPs points](#custom.shape)
    -   [Vertical lines](#custon.vlines)
    -   [Legend](#custom.legend)
    -   [Output](#custom.output)
        -   [1-region mode](#custom.output.1reg)
        -   [Comma-separated N regions](#custom.output.Ncomma)
    -   [Delimiter](#misc.delimiter) 
-   [MISCELLANEOUS ARGUMENTS](#misc) 
    -   [Delimiter](#misc.delimiter)
    -   [Decimal](#misc.decimal)
    -   [Threads](#misc.threads)
-   [BATCH PROCESSING](#batch)
    -   [Comma separation](#batch.comma)
    -   [File](#batch.file)

## **INTRODUCTION** {#intro}

Here you will find a quick **Getting Started** guide on how to use this handy tool.

In the first part of this tutorial you will see a chapter about the [CONFIGURATION](#config) of the script. Do not panic, you should be able to execute it fairly simply without issues. Then you will find the [ESSENTIAL ARGUMENTS](#essential) (consisting of the obligatory core arguments). Then, in the next section you will see the [CUSTOMIZATION ARGUMENTS](#custom) (where each will add layers of customization to the generated plot) and finally the [MISCELLANEOUS ARGUMENTS](#misc).

The last sections included, [BATCH PROCESSING](#batch) contains the instruction on how to produce multiple plots with a single execution of the script.

[⤴️](#top)

## **CONFIGURATION** {#config}

*INDEX OF SECTION*

-   [Package management](#conf.packages)
-   [Running the script in windows](#conf.windows)

[⤴️](#top)

This script has been tested in R `4.3.0`. **Correct functioning of the script is guaranteed in version `>4.0`.** There is no guarantee that the script would work in R versions below `4.0`.

#### **Package management** {#conf.packages}

This script will **automatically install all required packages**. This may cause the first execution of the script to be substantially longer.

[⚠️ If in your first execution you encounter an error related to `install.packages` or `CRAN` or `bioCmanager` or `Path not writeable` please use re-launch the script using `sudo`.]{style="color:salmon"}

[In Windows, you will need to **install the `gsudo` tool** (which enables the use of `sudo` in Windows) by typing `winget install gerardog.gsudo` (and accept the license) in the Windows terminal (see]{style="color:salmon"} [Running the script in windows](#conf.windows) [to know how to use it). Once you have `gsudo` installed you need to **close and re-open the terminal.**]{style="color:salmon"}

[Then, the first time execute the script like this to install the packages:]{style="color:salmon"}

```{bash}
sudo X:\path\to\Rscript.exe X:\path\to\genomic_landscape -h
```

[⤴️](#top)

[⤴️ section](#config)

#### **Running the script in windows** {#conf.windows}

To run the script in Windows you will **need to use the Windows terminal**. If you have some experience with the linux terminal the use of the windows terminal that we will do here is quite similar to the use of the linux terminal.

To launch the terminal click **WINDOWS+R** and then write `cmd`, the windows terminal will open:

![](assets_genomic_landscape/cmd.png){width="410"}

In Windows you will **need to use the tool `Rscript.exe`**. You should locate the tool inside a folder named `bin` that will be inside the folder where you have R installed. An example of where `Rscript.exe` can be locates is `"C:\Program Files\R\R-4.3.1\bin\Rscript.exe"`

Once you will have your `Rscript.exe` located you can execute the script like this:

```{bash}
"C:\Program Files\R\R-X.X.X\bin\Rscript.exe" X:\path\to\genomic_landscape ARGUMENTS
```

Consider, that if it is your first time using it **you will probably need to install the packages.** To do so, refer to [package management](#conf.packages)

Remember that in Windows you can also use relative and full paths but you must **use the backslash `"\"` as the directory separator** and all directories are children of some HDD partitions which named with a **capital letter followed by colon** (`C:, D:, E:...`).

Also, in Windows it is common to use spaces in file names or folders. **If your folder or file contains spaces, you need to use commas: "".**

Finally, `cd` will do as in linux and the equivalent to `ls` is `dir`.

[⤴️](#top)

[⤴️ section](#config)

#### **Running the script in linux** {#conf.linux}

Before launching the script in linux, you must run `where_ir_R`. Like this:

```{bash}
./where_is_R
```

This will automatically locate the instance of `Rscript` in your computer and use it in subsequent executions of `genomic_landscape`. You will not need this script anymore.

[⤴️](#top)

[⤴️ section](#config)

## **ESSENTIAL ARGUMENTS** {#essential}

*INDEX OF SECTION*

-   [GTF Annotation data](#essential.gtf)
-   [Region](#essential.region)
    -   [Coordinates](#essential.region.coords)
    -   [Surrounding base-pairs to an element](#essential.region.element)
        -   [Coordinates as the element](#essential.region.element.coordinates)
        -   [Gene as the element](#essential.region.element.gene)
        -   [Transcript as the element](#essential.region.element.transcript)
-   [SNPs data](#essential.snps)

[⤴️](#top)

### ***GTF Annotation data `-g || --gtf`*** {#essential.gtf}

`Syntax: -g e! RELEASE | file.gtf(.gz)`

`Example: -g 110 | ./reference/Sus_scrofa.Sscrofa11.1.110.gtf`

The script **REQUIRES the annotation data in the gtf format**. The script accepts both compressed and uncompressed gtf files.

There are 2 ways to load the annotation:

#### Download the annotation from the ensembl! servers {#essential.gtf.down}

If you write the **ensembl! release number** that you desire the script will automatically connect to the ensembl! servers and download it for you.

*Here the GTF corresponding to the release 99 of ensembl will be downloaded and used:*

```{bash}
genomic_landscape -g 99 ...
```

The file will be downloaded in your R temporal directory.

[⚠️ If you experiment any issue you might need to run the script as administrator (`sudo`). ⚠]{style="color:salmon"}️

#### Local file {#essential.gtf.local}

If you have the gtf file of your interest in your local computer you can use it. To do so, simply give the file as the argument:

```{bash}
genomic_landscape -g /home/fllobet/REFERENCE/Sus_scrofa.Sscrofa11.1.107.gtf 
```

Obviously, this option is faster (as there is no need to connect to the internet).

[⤴️](#top)

[⤴️ section](#essential)

### ***Region `-r || --region`*** {#essential.region}

Several options can be used to **define the genomic region** that will be plotted:

#### **Coordinates** {#essential.region.coords}

A combination of chromosome and coordinates can be used to plot a genomic region. To do so, you need use the standard syntax:

**`chr:start-end`**

```{bash}
genomic_landscape -g "Sus_scrofa.Sscrofa11.1.107.gtf" -r  14:133871029-136276204 -s "./results/ENSSSCG00000010742_UROS_SexBatch.tsv" 
```

![](assets_genomic_landscape/plt01_14_133871029_136276204.jpg){width="1040"}

[⤴️](#top)

[⤴️ section](#essential)

#### **Surrounding base-pairs to an element** {#essential.region.element}

If you want to show **a window surrounding a specific region, position, transcript or gene** you can do so. The syntax is quite simple:

**`bp.OBJECT.bp`**

The 'bp' are the **upstream and downstream base-pairs that you desire to add to either extreme of the OBJECT**. They are independent so you can add whatever value you want to either extreme.

[⤴️](#top)

[⤴️ section](#essential)

List of accepted objects:

-   [**Coordinates:**]{#essential.region.element.coordinates}

    Either **1 single position** or a combination of **2 coordinates** (as before, divided by '-'). Chromosome is required.

    *Here 1 Kb upstream and 1 Kb downstream of the indicated coordinates will be plotted:*

    ```{bash}
    genomic_landscape -g "Sus_scrofa.Sscrofa11.1.107.gtf" -r  1000.14:1338761029-136276204.1000 -s "./results/ENSSSCG00000010742_UROS_SexBatch.tsv" 
    ```

    ![](images/02_1000_14_133871029_136276204_1000.jpg){width="1040"}

    *Here 1 Mb upstream and 5 Mb downstream of the indicated genomic position will be plotted:*

    ```{bash}
    genomic_landscape -g "Sus_scrofa.Sscrofa11.1.107.gtf" -r  1000000.14:1338761029.5000000 -s "./results/ENSSSCG00000010742_UROS_SexBatch.tsv" 
    ```

    ![](assets_genomic_landscape/plt02_1000000_14_133871029_5000000.jpg){width="1040"}

    [⤴️](#top)

    [⤴️ section](#essential)

-   [**Gene:**]{#essential.region.element.gene}

    You can use either the [**ensembl! ID**]{style="color:deepskyblue;"} or the **gene name**.

    *Here 1 Mb upstream and 1 Mb downstream of FADS1 will be plotted:*

    ```{bash}
    genomic_landscape -g "Sus_scrofa.Sscrofa11.1.107.gtf" -r  1000000.FADS1.1000000 -s "./results/ENSSSCG00000024015_FADS1_SexBatch.tsv" 
    ```

    ![](assets_genomic_landscape/plt03_100000_FADS1_100000.jpg){width="1040"}

    [⤴️](#top)

    [⤴️ section](#essential)

-   [**Transcript:**]{#essential.region.element.transcript}

    Like in genes, you can use the [**ensembl! ID**]{style="color:deepskyblue;"} or the **transcript name**.

    [If you are using the transcript ID keep in mind that the **number after a dot that is found in the ensembl web is not part of ID**, it is an indicator of version. To use e! ID use all the characters before this dot: `ENSSSCT00000014288.2 = ENSSSCT00000014288`]{style="color:deepskyblue;"}

    *Here the [flag `-t`](#custom.transcripts) will be toggled on to plot individual transcripts instead of canonical transcripts. The plot will be from -2 Kb from the TSS to +2 Kb from the TES*

    ```{bash}
    genomic_landscape -g "Sus_scrofa.Sscrofa11.1.107.gtf" -r 2000.ENSSSCT00000014288.2000 -s "./results/ENSSSCG00000024015_FADS1_SexBatch.tsv" -t
    ```

    ![](assets_genomic_landscape/plt04_2000_ENSSSCG00000024015_2000.jpg){width="1040"} [⤴️](#top)

    [⤴️ section](#essential)

<!-- -->

-   [**File:**]{#essential.region.element.file}

    You can provide a file of regions that contains genomic coordinates of your interest regions. The script will automatically extract the region corrdinates for you.

    Your file must have a **minimum of 3 columns**:

    -   Chromosome

    -   Start

    -   End

    The name of these columns can be any as you need to provide it in this way:

    `FILE='Name of the CHR column':'Name of the START column'-'Name of the END column'`

    If you write your region like this you would trigger [BATCH PROCESSING](#batch) of all the regions in this file, go to that section if you desire to do so.

    By contrast, if you have the regions file and desire to **plot 1 single region** you can do it by adding **`:rN`** to the previous expression. In that case, you are telling the script to use row number **`N`**:

    -   `FILE='Name of the CHR column':'Name of the START column'-'Name of the END column':rN`

    [⚠ Keep in mind that if you have your regions file open in Excel the number of rows for R will be -1 as the header is not considered by R.]{style="color:salmon;"}

    [Unfortunately, for now, you need to provide manually the SNPs data file ([-s argument](#essential.snps))]{style="color:salmon;"}

    *Here the region located in row number 122 is plotted:*

    ```{bash}
    genomic_landscape -g Sus_scrofa.Sscrofa11.1.107.gtf -r regions.tsv=Chr:Start-End:r122 -s ./output/ENSSSCG00000001475_SLC39A7_SexBatch.tsv -S 'abs(Beta)'
    ```

    ![](assets_genomic_landscape/plt05_MTPGN_70KImpWGS_eGWAS_RsLV_RES_globalFDR_cisTrans_regions_topSNPs2_tsv_Chr_Start_End_r122.jpg){width="1040"}

    [⤴️](#top)

    [⤴️ section](#essential)

### *SNPs data `-s || --snps`* {#essential.snps}

`Syntax: -s FILE`

`Example: -s ./results/ENSSSCG00000024015_FADS1_SexBatch.tsv`

Besides the annotation data, in order for this script to function you will need to **load SNPs data** (probably results of a GWAS analysis). The input data has to have a **specific structure with 4 mandatory columns**. Besides these 4 columns you can have as many columns as you want.

The script is based in the output of GCTA, so if the SNP data is of this kind, no changes to the SNPs data are required.

Here the names of columns must be:

-   Chr

-   Pos

-   p_val

-   `--filter_column` This column is the column that will be used **to color in green the SNPs that have the minimum value of this column**. Usually it will be either FDR_global, FDR_local or p-value. This column can have any name. Refer to [`--filte-   [Output](#custom.output)
      -   [1-region mode](#custom.output.1reg)
      -   [Comma-separated N regions](#custom.output.Ncomma)r_column`](#custom.filter_column) for a detailed explanation. By default, this column is `FDR_global`.

    [🔎 However, as long as it contains numeric values, it can be any column. For instance, if you want to differentiate (in green) the 1st SNP of the data you could use Pos as filter_column.]{style="color:teal;"}

If you are using the [BATCH PROCCESING](#batch) strategy you can provide the path where you have your SNPs data files and the files will be automatically detected. Refer to that section for more information.

[⤴️](#top)

[⤴️ section](#essential)

## **CUSTOMIZATION ARGUMENTS** {#custom}

*INDEX OF SECTION*

[CUSTOMIZATION ARGUMENTS](#custom)

-   [Filter column](#custom.filter_column)
-   [Transcripts](#custom.transcripts)
-   [Alpha](#custom.alpha)
-   [Ensembl! uncharacterized](#custom.ensembl)
-   [Name of the region](#custom.name)
-   [Size of the SNPs points](#custom.size)
-   [Shape of the SNPs points](#custom.shape)
-   [Vertical lines](#custon.vlines)
-   [Legend](#custom.legend)
-   [Output](#custom.output)
      -   [1-region mode](#custom.output.1reg)
      -   [Comma-separated N regions](#custom.output.Ncomma)

[⤴️](#top)

### ***Filter column `-f || --filter_column`*** {#custom.filter_column}

`Syntax: -f COLUMN`

`Example: -f p-value`

[`DEFAULT: FDR_global`]{style="color:darkcyan;"}

Simply the name of [**the column that you want to use to color in green the SNPs that have the minimum value of this column**]{style="color:darkolivegreen;"} and are significant. Usually it will be either `FDR_global`, `FDR_local` or `p-value`.

By default, (if this argument is not provided) the column `FDR_global` is used.

Besides, using the argument `--alpha` you can set a different value for the significance threshold of this column, which is set to 0.05 by default.

Go to [`--alpha`](#custom.alpha) to see an example using both arguments.

[⤴️](#top)

[⤴️ section](#custom)

### ***Transcripts `-t || --transcripts`*** {#custom.transcripts}

`Syntax: -t`

By default, only "genes" are plotted. *Understanding "gene" as the canonical transcript of the gene*. If you **toggle this flag on** (write it in the command line) you will now **plot all the individually annotated transcripts of any gene found within your interest region**.

*Without the flag:*

![](assets_genomic_landscape/plt06_500_XRRA1_500.jpg){width="1040"}

*With the `--transcripts` flag:*

```{bash}
genomic_landscape -g Sus_scrofa.Sscrofa11.1.107.gtf -r 500.XRRA1.500 -s ./results/ENSSSCG00000021702_XRRA1_SexBatch.tsv -t
```

![](assets_genomic_landscape/plt07_500_XRRA1_500_wt.jpg){width="1040"}

[🔎 Notice that in the second plot **the 5' and 3' UTR regions differentiated because they are in a lighter tone**. This feature is only activated when the `--transcripts` flag is on.]{style="color:teal;"}

[⤴️](#top)

[⤴️ section](#custom)

### ***Alpha `-a || --alpha`*** {#custom.alpha}

`Syntax: -a VALUE`

`Example: -a 0.01`

[`DEFAULT: 0.05`]{style="color:darkcyan;"}

The value that the user decides to use as the threshold for the SNP data. It will be used to filter this SNP data (filtered out SNPs will be in grey) and to position the [**red threshold line**]{style="color:darkred;"} in the plot.

By default, **this threshold will be effective over the FDR_global column**. To change the column to other columns of you SNPs data table, use the argument [`--filter_column`](#custom.filter_column).

*Here the `FDR_local` column is used with the alpha set to `0.000001`:*

```{bash}
genomic_landscape -g Sus_scrofa.Sscrofa11.1.107.gtf -r 999999.IGFBP1.495000 -s ./output/ENSSSCG00000016728_IGFBP1_SexBatch.tsv -f FDR_local -a 0.000001
```

![](assets_genomic_landscape/plt08_999999_IGFBP1_495000.jpg){width="1040"}

[⤴️](#top)

[⤴️ section](#custom)

### *Ensembl! uncharacterized `-e || --ensembl_uncharacterized`* {#custom.ensembl}

`Syntax: -e`

By default, only "known" genes are plotted. That is, genes that we know the name of. You can toggle this flag if you desire to **plot both the characterized and uncharacterized genes** (the ones that only have [ensembl! ID]{style="color:deepskyblue;"}).

*A cis-eQTL of an uncharatherized gene without the flag:*

![*Without the -e flag in this region there is no gene*](images/25000_ENSSSCG00000028461_25000_No_e.jpg){width="1040"}

*With the `--ensembl_uncharacterized` flag:*

![](assets_genomic_landscape/08_e_25000_ENSSSCG00000028461_25000.jpg){width="1040"}

[⤴️](#top)

[⤴️ section](#custom)

### ***Name of the region `-n || --name`*** {#custom.name}

`Syntax: -n STRING`

`Example: -f 'PPARA cis-eQTL'`

Quite self-explanatory. By default, **the name of the plot is automatically extracted from the region that you provide**, however you **can specify any string** as the region name which will replace this automatic name.

[⤴️](#top)

[⤴️ section](#custom)

### ***Size of the SNP points `-S || --size_column`*** {#custom.size}
-   [Delimiter](#misc.delimiter) 
-   [Decimal](#misc.decimal)
-   [Threads](#misc.threads)
`Syntax: -S transformation(COLUMN)`

`Example: -S "abs(Beta)"`

The **size of the points can be mapped to a COLUMN of the SNPs data**. You can also apply **simple transformations** to the data if you write the code that you would need to do so.

[⚠️ You are limited to **1-single function** (log, abs, as.numeric, as.factor...) which has an **output of equal length to the COLUMN**. *For instance, you can not use the mean function (because it returns 1 single value)*️ ⚠]{style="color:salmon;"}️

The transformation is **completely optional**. If you apply any transformation you **must use quotations** to avoid issues with the parenthesis.

[🔎 Between this aesthetic and shape this one is better suited for numerical columns and shape is better suited for categorical values.]{style="color:teal;"}

See [`--shape`](#custom.shape) for an example utilizing both.

[⤴️](#top)

[⤴️ section](#custom)

### ***Shape of the SNP points `-P || --shape_column`*** {#custom.shape}

`Syntax: -P transformation(COLUMN)`

`Example: -P "1/(p_val)"`

The **shape of the points can be mapped to a COLUMN of the SNPs data**. You can also apply **simple transformations** to the data if you include the function to do so.

[⚠️ You are limited to **1-single function** (log, abs, as.numeric, as.factor...) which has an **output of equal length to the COLUMN**. *For instance, you can not use the mean function (because it returns 1 single value)*️ ⚠]{style="color:salmon;"}

*In the following example both [size](#custom.size) and [shape](#custom.shape) are set to custom values. Size is set to the frequency (Freq column) of the allele. Shape is set to the A1 allele (A1 column), it is converted to a factor. The legend is visible by using the [-L](#custom.legend) flag:*

```{bash}
genomic_landscape -g Sus_scrofa.Sscrofa11.1.107.gtf -r 99999.TARS1.99999 -s ./output/ENSSSCG00000016817_TARS1_SexBatch.tsv -t -L -S "Freq" -P "as.factor(A1)"
```

![](assets_genomic_landscape/plt09_size_shape_99999_TARS1_99999.jpg){width="1040"}

[⤴️](#top)

[⤴️ section](#custom)

### *Vertical lines `-V || --vertical_lines`* {#custon.vlines}

`Syntax: -V transformation(COLUMN) OR posA,posB,posC...`

`Example: -V "Pos" OR 1250000.1260000.1350000`

Besides the automatically plotted purple vertical lines that mark either the defined region or the extremes of the selected genomic object, you can include **any vertical lines that you wish**.

You can either provide:

-   A **dot-separated list of coordinates** (that are within the extremes of the plotted region). No chromosome needed.

-   The **name of a column of the SNPs data set** (obviously this column must have coordinates).

*Here the `Pos` column is used to locate the position of the SNPs. Useful for further investigations regarding these SNPs.*

![](assets_genomic_landscape/11_500_PHACTR2_500.jpg){width="1040"}

[⚠️ This argument can only be used in 1-region ️mode]{style="color:salmon;"}

[⤴️](#top)

[⤴️ section](#custom)

### ***Legend `-L || --legend`*** {#custom.legend}

`Syntax: -L`

Quite self-explanatory. By default the legend is not present. If custom [shape](#shape) or [size](#size) are used, the legend will show accordingly, provided that the legend is turned on: `-L`

[⤴️](#top)

[⤴️ section](#custom)

### ***Ouput `-o || --output`*** {#custom.output}

`Syntax: -o FILE.jpg OR "FILE_A.png,FILE_B.png,FILE_C.png"...`

`Example: -V FASD1.jpg OR "FADS1.pdf,FADS2.pdf,FADS3.pdf"`

By default the output file name will be acquired from the string given to [`--region`](#essential.region). If you want to provide a custom output file name you can do so using this argument. The argument function differently according to the number of regions that are being processed:

#### *1 region mode:* {#custom.output.1reg}

In the 1-region mode, you just need to include **the file name that you would like the region plot to be saved as**.

[⚠️ The output file name must end in either `.png`, `.jpg (or .jpeg)` or `.pdf` ]{style="color:salmon;"}

[⤴️](#top)

[⤴️ section](#custom)

#### *Comma-separated batch processing mode:* {#custom.output.Ncomma}

When using the [comma-separated batch processing mode](#batch.comma) you could be interested in providing custom output file names. If you desires to do so, **you can provide them comma-separated**.

[⚠️ **The order of the files must match the order of the regions** (see [comma-separated batch processing](#batch.comma) mode for a detailed explanation)️ ⚠]{style="color:salmon;"}

[⤴️](#top)

[⤴️ section](#custom)

## **MISCELLANEOUS ARGUMENTS** {#misc}

*INDEX OF SECTION*

-   [Delimiter](#misc.delimiter) 
-   [Decimal](#misc.decimal)
-   [Threads](#misc.threads)

[⤴️](#top)

### ***Delimiter `--delimiter`*** {#misc.delimiter}

`Syntax: --delimiter CHARACTER`

`Example: --delimiter ";"`

[`DEFAULT: "\t"`]{style="color:darkcyan;"}

By default, this script will use `\t` as the delimiter of both the regions file (if provided) and the SNPs data file. If your files use a different column delimiter, use this argument.

[⤴️](#top)

[⤴️ section](#misc)

### ***Decimal `--decimal`*** {#misc.decimal}

`Syntax: --delimiter CHARACTER`

`Example: --delimiter ","`

[`DEFAULT: "."`]{style="color:darkcyan;"}

By default, this script will use a dot `.` as the decimal of the SNPs data file. If your files use a different character, use this argument.

[⤴️](#top)

[⤴️ section](#misc)

### ***Threads `--threads`*** {#misc.threads}

`Syntax: --threads N`

`Example: --threads 16`

[`DEFAULT: "N cores of the machine"`]{style="color:darkcyan;"}

This argument is only suitable when doing [the batch processing mode extracting the regions from a file](#batch.file). By default the maximum number of available cores are used. 

[⤴️](#top)

[⤴️ section](#misc)

## **BATCH PROCESSING** {#batch}

*INDEX OF SECTION*

-   [Comma separation](#batch.comma)
-   [File](#batch.file)

Besides plotting 1 region per execution of the script (any of the previous examples) this scripts allows **"batch processing" of multiple regions.**

There are 2 ways to trigger this batch processing feature.

### ***Comma separation*** {#batch.comma}

If you want to plot many specific regions you can **write them all in the `--regions` argument, separated by commas**.

[⚠️ You must **manually ensure that the SNP data file that you provide matches the regions that you desire to plot.** If all the regions belong to the same SNPs data file, you do not need to repeat this file. ️ ]{style="color:salmon;"}

*Here, a zoom in of FADS1 would be done by reducing the number of leading and tailing base-pairs. Since, **all the regions use the same SNP data file, only 1 is provided.***

```{bash}
genomic_landscape -g Sus_scrofa.Sscrofa11.1.107.gtf -r 10000000.FADS1.10000000,1000000.FADS1.1000000,100000.FADS1.100000,10000.FADS1.10000,1000.FADS1.1000,100.FADS1.100,10.FADS1.10,1.FADS1.1 -s ./output/ENSSSCG00000024015_FADS1_SexBatch.tsv -t
```


*Here, three regions will be plotted at once. Hence three SNP data files are provided. **Notice that although that 2 regions are of the same gene, the SNP data is provided independently and following the order in the regions**. Likewise, if you want to provide output file names you must provide them in the sequential order of the regions and must provide the same number of output file names than of regions (see [`--output`](#custom.output.Ncomma) for more information).*

```{bash}
genomic_landscape -g Sus_scrofa.Sscrofa11.1.107.gtf -r 10000.FUCA2.10000,1000.PRRT1B.1000,1000.FUCA2.1000 -s './output/ENSSSCG00000004133_FUCA2_SexBatch.tsv,./output/ENSSSCG00000031465_PRRT1B_SexBatch.tsv,./output/ENSSSCG00000004133_FUCA2_SexBatch.tsv'  -S 'abs(Beta)'
```

[⤴️](#top)

[⤴️ section](#batch)

### ***File*** {#batch.file}

As aforementioned in the [use of a file within `--region` argument](#essential.region.file) **when you provide a string with the following syntax you trigger the batch processing mode that automatically extracts all the regions from the provided regions file and generates the plots.**

`Syntax: -r FILE=Column of "Chr":"COLUMN of START"-"COLUMN of END"`

`Example: -r regions.tsv=Chr:Start-End`

In this specific case you don not need to provide a text file in the [SNPs data argument](). Instead, it is **enough to provide the path where you can find this type of files.** Obviously, ensure that all the SNP data files that you need are inside this path.

[⚠️ Nonetheless, you can still provide a comma-separated list of SNPs data files but it is up to you to ensure that the order of this list matches the natural order of the text file. ]{style="color:salmon;"}

*Here all the regions of file regions.tsv will be plotted by gathering the corresponding SNPs file form ./output/ using all the default parameters:*

```{bash}
genomic_landscape -g Sus_scrofa.Sscrofa11.1.107.gtf -r regions.tsv=Chr:Start-End -s ./output/ 
```

This type of batch processing is useful **to get a zoom in from all the regions defined in your GWAS analysis**. It could be easily included to your GWAS pipeline.

Besides, this type of batch processing **is substantially faster because the overhead of loading the GTF and the regions file is just executed once. In addition, this script benefits from parallel processing (see [--threads](#misc.threads) for more inforamtion)to minimize execution time**.

By contrast, **the 1-region execution mode (or the comma-separated batch execution mode) are more useful when you have one or several target regions and you want to explore them in a detailed fashion.**

[⤴️](#top)

[⤴️ section](#batch)
