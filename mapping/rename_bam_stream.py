import argparse
import fileinput

parser = argparse.ArgumentParser(description='Remove a prefix from the contig names in a SAM stream')
parser.add_argument('-f', help='FASTA index (.fai) of the reference', required=True)
parser.add_argument('-p', help='prefix to remove', required=True)
args = parser.parse_args()


def removePrefix(seqn, pref_to_rm):
    if seqn.startswith(pref_to_rm):
        return seqn[len(pref_to_rm):]
    return seqn


# contig names and lengths from the .fai (already without prefix)
snam = []
slen = []
with open(args.f) as fai:
    for line in fai:
        fields = line.rstrip().split('\t')
        snam.append(fields[0])
        slen.append(fields[1])

# SAM stream: replace the @SQ header lines, strip the prefix from the alignment lines
write_sq = True
for line in fileinput.input(files='-'):
    line = line.rstrip()
    if line[0] == '@':
        if line.startswith('@SQ'):
            if write_sq:
                for ii in range(len(slen)):
                    print('@SQ\tSN:{}\tLN:{}'.format(snam[ii], slen[ii]))
                write_sq = False
            continue
        print(line)
    else:
        line = line.split('\t')
        line[2] = removePrefix(line[2], args.p)   # contig
        line[6] = removePrefix(line[6], args.p)   # mate contig
        print('\t'.join(line))
