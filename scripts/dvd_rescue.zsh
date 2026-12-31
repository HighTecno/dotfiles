#!/bin/zsh

# ==============================
# Full DVD Rescue & Processing Script (with Logging)
# ==============================

# Ask user for output folder
read "out_dir?Enter the folder to save ISO/MKV files (e.g., /home/$USER/Movies): "
mkdir -p "$out_dir"

# Ask for ISO name
read "iso_name?Enter a name for the ISO file (no extension): "
iso_path="$out_dir/${iso_name}.iso"
log_path="$out_dir/${iso_name}_ddrescue.log"

# Ask for number of retries for damaged sectors
read "retries?Enter number of retries for damaged sectors (0 for none): "

# Main process log (all steps)
process_log="$out_dir/${iso_name}_full_process.log"

echo "\nOutput directory: $out_dir" | tee -a "$process_log"
echo "ISO will be saved as: $iso_path" | tee -a "$process_log"
echo "Retries set to: $retries" | tee -a "$process_log"

# -----------------------------
# Step 1: Rescue DVD
# -----------------------------
echo "\n[1/4] Rescuing DVD from /dev/sr0..." | tee -a "$process_log"

# First pass: non-trimmed blocks
sudo ddrescue -n /dev/sr0 "$iso_path" "$log_path" 2>&1 | tee -a "$process_log"

# Retry damaged blocks if requested
if [[ $retries -gt 0 ]]; then
  echo "\nRetrying damaged blocks ($retries retries)..." | tee -a "$process_log"
  sudo ddrescue -r"$retries" /dev/sr0 "$iso_path" "$log_path" 2>&1 | tee -a "$process_log"
fi

echo "\nDVD rescue complete. ISO saved at $iso_path" | tee -a "$process_log"

# -----------------------------
# Step 2: Rip with MakeMKV
# -----------------------------
if ! command -v makemkvcon &>/dev/null; then
  echo "\nMakeMKV not found. Install it to rip ISO into MKV." | tee -a "$process_log"
else
  read "rip_choice?Rip ISO with MakeMKV now? [y/N]: "
  if [[ $rip_choice =~ ^[Yy]$ ]]; then
    mkv_dir="$out_dir/${iso_name}_MKV"
    mkdir -p "$mkv_dir"
    echo "\nRipping ISO with MakeMKV to $mkv_dir..." | tee -a "$process_log"
    makemkvcon mkv "$iso_path" "$mkv_dir" 2>&1 | tee -a "$process_log"
    echo "\nMakeMKV rip complete." | tee -a "$process_log"
  fi
fi

# -----------------------------
# Step 3: Mux / Clean with MKVToolNix
# -----------------------------
if command -v mkvmerge &>/dev/null && [[ -d "$mkv_dir" ]]; then
  read "mkv_choice?Mux and clean MKV files with mkvmerge? [y/N]: "
  if [[ $mkv_choice =~ ^[Yy]$ ]]; then
    echo "\nCleaning MKV files..." | tee -a "$process_log"
    for mkvfile in "$mkv_dir"/*.mkv; do
      newfile="${mkvfile%.mkv}_clean.mkv"
      mkvmerge -o "$newfile" "$mkvfile" 2>&1 | tee -a "$process_log"
      echo "Processed $mkvfile -> $newfile" | tee -a "$process_log"
    done
    echo "\nMKVToolNix processing complete." | tee -a "$process_log"
  fi
fi

# -----------------------------
# Step 4: Upscale with Video2X
# -----------------------------
if command -v video2x &>/dev/null && [[ -d "$mkv_dir" ]]; then
  read "v2x_choice?Upscale MKVs with Video2X? [y/N]: "
  if [[ $v2x_choice =~ ^[Yy]$ ]]; then
    upscale_dir="$out_dir/${iso_name}_Upscaled"
    mkdir -p "$upscale_dir"
    echo "\nStarting Video2X upscaling..." | tee -a "$process_log"
    for mkvfile in "$mkv_dir"/*.mkv; do
      echo "Upscaling $mkvfile..." | tee -a "$process_log"
      video2x -i "$mkvfile" -o "$upscale_dir" 2>&1 | tee -a "$process_log"
    done
    echo "\nVideo2X upscaling complete. Files in $upscale_dir" | tee -a "$process_log"
  fi
fi

echo "\nAll done! Your files are in $out_dir" | tee -a "$process_log"
