# Wordle Assist

A native desktop utility designed to crack the Wordle code. Using the speed of Lazarus and Pascal, this tool processes word lists alongside the frequency data to narrow down the most probable words based on the input clues

*December 2026 preview*

![preview_jan_2026.png](./preview_dec_2026.png)

*January 2026 preview*

![preview_jan_2026.png](./preview_jan_2026.png)

*December 2025 preview*

![preview_dec_2025.png](./preview_dec_2025.png)

## Requirements

- Lazarus IDE (tested using v4.6)
- Free Pascal Compiler (tested using version 3.3.1 on Windows 10)
- The word list `TWL06.txt` obtained from Peter Norvig's webpage [https://www.norvig.com/ngrams/](https://www.norvig.com/ngrams/)
- The frequency list `count_1w.txt` obtained from the same page as `TWL06.txt`
- Perl to build the word lists

## Building

### Word lists

Build the word lists with Perl:

- `build_wordlist.pl` to produce `words_5letters.txt`
- `build_freqlist.pl` to produce `freqlist_5letters.txt`

The original word list & frequency list are not included in this repo. You should download them from the source linked above

### Application

- Make sure `words_5letters.txt` and `freqlist_5letters.txt` are already built
- Open `project.lpi` with Lazarus IDE
- Change the build mode to **release**
- Build & Run
