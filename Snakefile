import glob
import re

accel_files = glob.glob("data/original/accel/accel-*.txt")
ACC_PID = [int(re.search(r"accel-(\d+).txt",f).group(1)) for f in accel_files]

rule all:
    input:
        "logs/1-datachecks.log",
        "logs/2-datafix.log",
        "data/derived/accel_filenames.txt",
        "logs/3-datagenerate.log",
        "data/derived/datamatch.txt",
        "data/derived/body_measurements.csv",
        "logs/4-datamerge.log"

    
rule check_data:
    input:
        "data/original/BMX_D.csv",
        expand("data/original/accel/accel-{pid}.txt",pid=ACC_PID)
    output:
        "logs/1-datachecks.log"
    shell: """
        cd code
        bash 1-datachecks.sh > ../logs/1-datachecks.log
        """

rule fix_data:
    input:
        "logs/1-datachecks.log",
        expand("data/original/accel/accel-{pid}.txt",pid=ACC_PID)
    output:
        "logs/2-datafix.log",
        "data/derived/accel_filenames.txt",
        expand("data/derived/accel/accel-{pid}.txt",pid=ACC_PID)
    shell: """
        cd code
        bash 3-datafix.sh > ../logs/2-datafix.log
        """

rule generate_sample:
    input:
        "logs/2-datafix.log",
        "data/derived/accel_filenames.txt",
        "data/original/BMX_D.csv"
    output:
        "logs/3-datagenerate.log",
        "data/derived/datamatch.txt"
    shell: """
        cd code
        bash 3-datagenerate.sh > ../logs/3-datagenerate.log
        """

rule merge_data:
    input:
        "data/original/DEMO_D.XPT",
        "data/original/BMX_D.csv",
        "logs/3-datagenerate.log",
        "data/derived/datamatch.txt"
    output:
        "data/derived/body_measurements.csv",
        "logs/4-datamerge.log"
    shell: """
        cd code
        Rscript 4-datamerge.r > ../logs/4-datamerge.log
    """