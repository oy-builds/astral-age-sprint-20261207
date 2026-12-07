#!/bin/bash
# ASTRAL AGE — pilot for an 80s New Age space magic fantasy series.
# Builds video.mp4 (1080x1920, 48 s, H.264 + AAC) entirely from ffmpeg
# lavfi procedural sources: gradient nebulae, blurred-noise clouds,
# geq starfields, rings, crystal triangles and a hooded-traveller
# silhouette drawn with geq expressions. No downloaded or stock assets.
# Audio is original synth pads made from ffmpeg sine sources.
# Run from the repo root:  ./make_video.sh
set -euo pipefail
cd "$(dirname "$0")"

W=1080; H=1920
FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
TMP=$(mktemp -d /tmp/astral-build.XXXXXX)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP"

# bg <c0> <c1> <c2> <cloudR> <cloudG> <cloudB> <out> — gradient nebula + two tinted cloud layers + stars
bg() {
  ffmpeg -v error -y \
    -f lavfi -i "gradients=s=${W}x${H}:c0=$1:c1=$2:c2=$3:x0=540:y0=0:x1=540:y1=1920" \
    -f lavfi -i "color=c=black:s=${W}x${H},noise=alls=100:allf=t+u,gblur=sigma=45,eq=contrast=1.7,lutrgb=r='val*$4':g='val*$5':b='val*$6'" \
    -f lavfi -i "color=c=black:s=${W}x${H},noise=alls=100:allf=t+u,gblur=sigma=90,eq=contrast=1.7,lutrgb=r='val*$4*0.5':g='val*$5*0.8':b='val*$6*0.9'" \
    -f lavfi -i "nullsrc=s=${W}x${H},geq=r='if(gt(random(0),0.9982),255,0)':g='if(gt(random(0),0.9982),235,0)':b='if(gt(random(0),0.9982),255,0)',gblur=sigma=0.7" \
    -filter_complex "[0][1]blend=all_mode=screen[c1];[c1][2]blend=all_mode=screen[c2];[c2][3]blend=all_mode=screen[bg]" \
    -map "[bg]" -frames:v 1 "$7"
}

# ring <cx> <cy> <r> <thick> <R> <G> <B> <out> — glowing ring, RGBA
ring() {
  ffmpeg -v error -y -f lavfi -i "nullsrc=s=${W}x${H},format=rgba,geq=r='if(lt(abs(hypot(X-$1,Y-$2)-$3),$4),$5,0)':g='if(lt(abs(hypot(X-$1,Y-$2)-$3),$4),$6,0)':b='if(lt(abs(hypot(X-$1,Y-$2)-$3),$4),$7,0)':a='if(lt(abs(hypot(X-$1,Y-$2)-$3),$4),255,0)'" \
    -filter_complex "[0]split[a][b];[b]gblur=sigma=16[glow];[a][glow]blend=all_mode=screen[ring]" \
    -map "[ring]" -frames:v 1 "$8"
}

# disc <cx> <cy> <R> <Rcol> <Gcol> <Bcol> <out> — glowing radial orb, RGBA
disc() {
  ffmpeg -v error -y -f lavfi -i "nullsrc=s=${W}x${H},format=rgba,geq=r='if(lt(hypot(X-$1,Y-$2),$3),255*pow(1-hypot(X-$1,Y-$2)/$3,1.2),0)':g='if(lt(hypot(X-$1,Y-$2),$3),255*pow(1-hypot(X-$1,Y-$2)/$3,1.2),0)':b='if(lt(hypot(X-$1,Y-$2),$3),255*pow(1-hypot(X-$1,Y-$2)/$3,1.2),0)':a='if(lt(hypot(X-$1,Y-$2),$3),255,0)',lutrgb=r='val*$4/255':g='val*$5/255':b='val*$6/255'" \
    -filter_complex "[0]split[a][b];[b]gblur=sigma=24[glow];[a][glow]blend=all_mode=screen[orb]" \
    -map "[orb]" -frames:v 1 "$7"
}

# crystal <cx> <top> <bottom> <halfwidth> <R> <G> <B> <out> — glowing triangle spire
crystal() {
  ffmpeg -v error -y -f lavfi -i "nullsrc=s=${W}x${H},format=rgba,geq=r='if(gt(Y,$2)*lt(Y,$3)*lt(abs(X-$1),$4*(Y-$2)/($3-$2)),255*(1-abs(X-$1)/($4*(Y-$2)/($3-$2)+1)),0)':g='if(gt(Y,$2)*lt(Y,$3)*lt(abs(X-$1),$4*(Y-$2)/($3-$2)),255*(1-abs(X-$1)/($4*(Y-$2)/($3-$2)+1)),0)':b='if(gt(Y,$2)*lt(Y,$3)*lt(abs(X-$1),$4*(Y-$2)/($3-$2)),255*(1-abs(X-$1)/($4*(Y-$2)/($3-$2)+1)),0)':a='if(gt(Y,$2)*lt(Y,$3)*lt(abs(X-$1),$4*(Y-$2)/($3-$2)),255,0)',lutrgb=r='val*$5/255':g='val*$6/255':b='val*$7/255'" \
    -filter_complex "[0]split[a][b];[b]gblur=sigma=20[glow];[a][glow]blend=all_mode=screen[cry]" \
    -map "[cry]" -frames:v 1 "$8"
}

# traveller mask (white hooded figure + staff on transparent), 1080x1920
ffmpeg -v error -y -f lavfi -i "nullsrc=s=${W}x${H},format=rgba,geq=r='if(gt(lt(hypot(X-540,Y-700),130)+gt(Y,780)*lt(Y,1780)*lt(abs(X-540),50+(Y-780)*0.24)+gt(X,742)*lt(X,758)*gt(Y,520)*lt(Y,1760),0),255,0)':g='if(gt(lt(hypot(X-540,Y-700),130)+gt(Y,780)*lt(Y,1780)*lt(abs(X-540),50+(Y-780)*0.24)+gt(X,742)*lt(X,758)*gt(Y,520)*lt(Y,1760),0),255,0)':b='if(gt(lt(hypot(X-540,Y-700),130)+gt(Y,780)*lt(Y,1780)*lt(abs(X-540),50+(Y-780)*0.24)+gt(X,742)*lt(X,758)*gt(Y,520)*lt(Y,1760),0),255,0)':a='if(gt(lt(hypot(X-540,Y-700),130)+gt(Y,780)*lt(Y,1780)*lt(abs(X-540),50+(Y-780)*0.24)+gt(X,742)*lt(X,758)*gt(Y,520)*lt(Y,1760),0),255,0)'" \
  -map 0 -frames:v 1 "$TMP/traveller.png"
# small version for distant shots
ffmpeg -v error -y -i "$TMP/traveller.png" -vf "scale=540:960" "$TMP/traveller-small.png"

# compose <bg> <overlays...> — overlays are "file:x:y" or "glow:file:x:y" (screen blend)
# simplified: each shot is composed explicitly below with ffmpeg overlay chains.

# --- SHOT 1 (0-6s): OPENING — traveller, sigil ring, title -----------------
bg 12002e 4a0066 8a1a8a 1.3 0.45 1.5 "$TMP/bg1.png"
ring 540 980 330 10 255 60 220 "$TMP/ring1.png"
ffmpeg -v error -y -i "$TMP/bg1.png" -i "$TMP/ring1.png" -i "$TMP/traveller.png" \
  -filter_complex "[2]split[m][mg];[mg]gblur=sigma=14,lutrgb=r='val*1.0':g='val*0.25':b='val*1.0'[rim];[m]lutrgb=r='val*0.07':g='val*0.03':b='val*0.13'[body];[0][1]overlay=0:0[s1];[s1][rim]overlay=0:0[s2];[s2][body]overlay=0:0[s3];[s3]drawtext=fontfile=$FONT:text='ASTRAL AGE':fontsize=120:fontcolor=white:borderw=4:bordercolor=0xFF66CC:x=(w-text_w)/2:y=240,drawtext=fontfile=$FONT:text='A NEW AGE SPACE FANTASY':fontsize=44:fontcolor=0xFFD9F2:borderw=2:bordercolor=0x660066:x=(w-text_w)/2:y=420[out]" \
  -map "[out]" -frames:v 1 "$TMP/still1.png"

# --- SHOT 2 (6-12s): CRYSTAL SPIRES -----------------------------------------
bg 001a33 004466 00aa99 0.3 1.1 1.2 "$TMP/bg2.png"
crystal 300 1100 1760 150 80 255 220 "$TMP/cry2a.png"
crystal 540 900 1780 190 200 255 255 "$TMP/cry2b.png"
crystal 800 1150 1760 130 0 220 200 "$TMP/cry2c.png"
ffmpeg -v error -y -i "$TMP/bg2.png" -i "$TMP/cry2a.png" -i "$TMP/cry2b.png" -i "$TMP/cry2c.png" -i "$TMP/traveller-small.png" \
  -filter_complex "[4]split[m][mg];[mg]gblur=sigma=10,lutrgb=r='val*0.3':g='val*1.0':b='val*0.9'[rim];[m]lutrgb=r='val*0.06':g='val*0.10':b='val*0.12'[body];[0][1]overlay=0:0[s1];[s1][2]overlay=0:0[s2];[s2][3]overlay=0:0[s3];[s3][rim]overlay=270:960[s4];[s4][body]overlay=270:960[out]" \
  -map "[out]" -frames:v 1 "$TMP/still2.png"

# --- SHOT 3 (12-18s): SIGIL CLOSE-UP ----------------------------------------
bg 2e001a 66004a cc2288 1.4 0.4 1.0 "$TMP/bg3.png"
ring 540 960 420 8 255 120 200 "$TMP/ring3a.png"
ring 540 960 300 5 80 240 255 "$TMP/ring3b.png"
disc 540 960 180 255 230 160 "$TMP/orb3.png"
disc 540 540 26 255 200 120 "$TMP/dot3a.png"
disc 540 1380 26 255 200 120 "$TMP/dot3b.png"
disc 120 960 26 255 200 120 "$TMP/dot3c.png"
disc 960 960 26 255 200 120 "$TMP/dot3d.png"
ffmpeg -v error -y -i "$TMP/bg3.png" -i "$TMP/ring3a.png" -i "$TMP/ring3b.png" -i "$TMP/orb3.png" -i "$TMP/dot3a.png" -i "$TMP/dot3b.png" -i "$TMP/dot3c.png" -i "$TMP/dot3d.png" \
  -filter_complex "[0][1]overlay=0:0[s1];[s1][2]overlay=0:0[s2];[s2][3]overlay=0:0[s3];[s3][4]overlay=0:0[s4];[s4][5]overlay=0:0[s5];[s5][6]overlay=0:0[s6];[s6][7]overlay=0:0[out]" \
  -map "[out]" -frames:v 1 "$TMP/still3.png"

# --- SHOT 4 (18-24s): CHROME PLANET -----------------------------------------
bg 000a2e 001a4d 1a3a8a 0.4 0.7 1.4 "$TMP/bg4.png"
disc 540 820 300 205 215 235 "$TMP/planet.png"
ffmpeg -v error -y -f lavfi -i "nullsrc=s=${W}x${H},format=rgba,geq=r='if(lt(abs(hypot((X-540)/1.35,Y-820)-300),10),220,0)':g='if(lt(abs(hypot((X-540)/1.35,Y-820)-300),10),230,0)':b='if(lt(abs(hypot((X-540)/1.35,Y-820)-300),10),255,0)':a='if(lt(abs(hypot((X-540)/1.35,Y-820)-300),10),255,0)'" \
  -filter_complex "[0]split[a][b];[b]gblur=sigma=12[glow];[a][glow]blend=all_mode=screen[er]" -map "[er]" -frames:v 1 "$TMP/ering.png"
disc 540 1780 520 255 120 90 "$TMP/horizon.png"
ffmpeg -v error -y -i "$TMP/bg4.png" -i "$TMP/horizon.png" -i "$TMP/planet.png" -i "$TMP/ering.png" \
  -filter_complex "[0][1]overlay=0:0[s1];[s1][2]overlay=0:0[s2];[s2][3]overlay=0:0[out]" \
  -map "[out]" -frames:v 1 "$TMP/still4.png"

# --- SHOT 5 (24-30s): THE PORTAL --------------------------------------------
bg 1a002e 660033 cc4400 1.4 0.6 0.3 "$TMP/bg5.png"
ring 540 900 200 6 255 80 200 "$TMP/ring5a.png"
ring 540 900 300 6 255 140 60 "$TMP/ring5b.png"
ring 540 900 400 6 80 220 255 "$TMP/ring5c.png"
disc 540 900 120 255 240 255 "$TMP/orb5.png"
ffmpeg -v error -y -i "$TMP/bg5.png" -i "$TMP/ring5a.png" -i "$TMP/ring5b.png" -i "$TMP/ring5c.png" -i "$TMP/orb5.png" -i "$TMP/traveller-small.png" \
  -filter_complex "[5]split[m][mg];[mg]gblur=sigma=10,lutrgb=r='val*1.0':g='val*0.3':b='val*0.9'[rim];[m]lutrgb=r='val*0.07':g='val*0.03':b='val*0.10'[body];[0][1]overlay=0:0[s1];[s1][2]overlay=0:0[s2];[s2][3]overlay=0:0[s3];[s3][4]overlay=0:0[s4];[s4][rim]overlay=270:960[s5];[s5][body]overlay=270:960[out]" \
  -map "[out]" -frames:v 1 "$TMP/still5.png"

# --- SHOT 6 (30-36s): THE CRYSTAL -------------------------------------------
bg 1a1200 664400 cc8800 1.4 1.0 0.3 "$TMP/bg6.png"
crystal 780 700 1800 260 255 220 140 "$TMP/cry6.png"
disc 780 700 90 255 250 220 "$TMP/orb6.png"
ffmpeg -v error -y -i "$TMP/bg6.png" -i "$TMP/cry6.png" -i "$TMP/orb6.png" -i "$TMP/traveller.png" \
  -filter_complex "[3]split[m][mg];[mg]gblur=sigma=14,lutrgb=r='val*1.0':g='val*0.7':b='val*0.2'[rim];[m]lutrgb=r='val*0.07':g='val*0.05':b='val*0.03'[body];[0][1]overlay=0:0[s1];[s1][2]overlay=0:0[s2];[s2][rim]overlay=-160:0[s3];[s3][body]overlay=-160:0[out]" \
  -map "[out]" -frames:v 1 "$TMP/still6.png"

# --- SHOT 7 (36-42s): CONSTELLATION -----------------------------------------
bg 0d0d1a 3a2a00 8a6a00 1.2 0.9 0.4 "$TMP/bg7.png"
ffmpeg -v error -y -f lavfi -i "nullsrc=s=${W}x${H},format=rgba,geq=r='if(lt(hypot(X-540,Y-700),260)*gt(hypot(X-640,Y-660),230),255,0)':g='if(lt(hypot(X-540,Y-700),260)*gt(hypot(X-640,Y-660),230),240,0)':b='if(lt(hypot(X-540,Y-700),260)*gt(hypot(X-640,Y-660),230),200,0)':a='if(lt(hypot(X-540,Y-700),260)*gt(hypot(X-640,Y-660),230),255,0)'" \
  -filter_complex "[0]split[a][b];[b]gblur=sigma=18[glow];[a][glow]blend=all_mode=screen[moon]" -map "[moon]" -frames:v 1 "$TMP/moon.png"
disc 300 1300 30 255 220 150 "$TMP/dot7a.png"
disc 780 1250 24 255 220 150 "$TMP/dot7b.png"
disc 540 1500 34 255 220 150 "$TMP/dot7c.png"
disc 220 1050 20 255 220 150 "$TMP/dot7d.png"
disc 880 1080 20 255 220 150 "$TMP/dot7e.png"
ffmpeg -v error -y -i "$TMP/bg7.png" -i "$TMP/moon.png" -i "$TMP/dot7a.png" -i "$TMP/dot7b.png" -i "$TMP/dot7c.png" -i "$TMP/dot7d.png" -i "$TMP/dot7e.png" \
  -filter_complex "[0][1]overlay=0:0[s1];[s1][2]overlay=0:0[s2];[s2][3]overlay=0:0[s3];[s3][4]overlay=0:0[s4];[s4][5]overlay=0:0[s5];[s5][6]overlay=0:0[out]" \
  -map "[out]" -frames:v 1 "$TMP/still7.png"

# --- SHOT 8 (42-48s): CLOSING — traveller returns, staff of light ----------
bg 12002e 4a0066 cc8800 1.2 0.6 1.2 "$TMP/bg8.png"
ring 540 980 330 10 255 200 90 "$TMP/ring8.png"
disc 750 520 70 255 250 220 "$TMP/orb8.png"
ffmpeg -v error -y -i "$TMP/bg8.png" -i "$TMP/ring8.png" -i "$TMP/orb8.png" -i "$TMP/traveller.png" \
  -filter_complex "[3]split[m][mg];[mg]gblur=sigma=14,lutrgb=r='val*1.0':g='val*0.75':b='val*0.25'[rim];[m]lutrgb=r='val*0.07':g='val*0.03':b='val*0.13'[body];[0][1]overlay=0:0[s1];[s1][2]overlay=0:0[s2];[s2][rim]overlay=0:0[s3];[s3][body]overlay=0:0[s4];[s4]drawtext=fontfile=$FONT:text='ASTRAL AGE':fontsize=120:fontcolor=white:borderw=4:bordercolor=0xCC8800:x=(w-text_w)/2:y=240,drawtext=fontfile=$FONT:text='EPISODE ONE - THE STAR GATE OPENS':fontsize=40:fontcolor=0xFFE9B8:borderw=2:bordercolor=0x660066:x=(w-text_w)/2:y=420[out]" \
  -map "[out]" -frames:v 1 "$TMP/still8.png"

# --- ASSEMBLE: slow zoom on each still (6 s each), hard cuts ----------------
for i in 1 2 3 4 5 6 7 8; do
  ffmpeg -v error -y -i "$TMP/still$i.png" \
    -vf "zoompan=z='1+0.10*on/179':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=180:s=1080x1920:fps=30,format=yuv420p" \
    -frames:v 180 -c:v libx264 -crf 18 -preset veryfast "$TMP/clip$i.mp4"
done

# --- AUDIO: original synth pads (sine drones + shimmer), 48 s ---------------
ffmpeg -v error -y \
  -f lavfi -i "sine=frequency=55:duration=48,volume=0.30,tremolo=f=0.1:d=0.6" \
  -f lavfi -i "sine=frequency=110:duration=48,volume=0.16" \
  -f lavfi -i "sine=frequency=164.81:duration=48,volume=0.12,tremolo=f=0.1:d=0.5" \
  -f lavfi -i "sine=frequency=220:duration=48,volume=0.10" \
  -f lavfi -i "sine=frequency=277.18:duration=48,volume=0.07,tremolo=f=0.12:d=0.5" \
  -f lavfi -i "sine=frequency=329.63:duration=48,volume=0.06" \
  -f lavfi -i "sine=frequency=880:duration=48,volume=0.03,tremolo=f=0.23:d=0.7" \
  -filter_complex "[0][1][2][3][4][5][6]amix=inputs=7:normalize=0,chorus=0.5:0.9:50|60|70:0.4|0.3|0.2:0.25|0.2|0.15:2|1.5|1,aecho=0.8:0.7:60|90:0.25|0.18,afade=t=in:st=0:d=3,afade=t=out:st=45:d=3,volume=0.85,aresample=48000[a]" \
  -map "[a]" -c:a pcm_s16le "$TMP/pad.wav"

# --- MUX ----------------------------------------------------------------------
ffmpeg -v error -y -i "$TMP/clip1.mp4" -i "$TMP/clip2.mp4" -i "$TMP/clip3.mp4" -i "$TMP/clip4.mp4" \
  -i "$TMP/clip5.mp4" -i "$TMP/clip6.mp4" -i "$TMP/clip7.mp4" -i "$TMP/clip8.mp4" -i "$TMP/pad.wav" \
  -filter_complex "[0:v][1:v][2:v][3:v][4:v][5:v][6:v][7:v]concat=n=8:v=1:a=0[v]" \
  -map "[v]" -map 8:a -c:v libx264 -crf 22 -preset medium -pix_fmt yuv420p -r 30 \
  -c:a aac -b:a 128k -movflags +faststart -t 48 video.mp4

echo "built video.mp4:"
ffprobe -v error -show_entries format=duration,size -show_entries stream=codec_name,width,height -of default=noprint_wrappers=1 video.mp4
