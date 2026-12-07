#!/usr/bin/env python3
"""Generates all high-resolution modular SVG illustrations (3/4 perspective elderly man,
wife portrait, stylized black phone-holding hand, muted vintage wallpaper, walnut wood grain,
wall clock, and phone UI) and renders them to antialiased PNGs via rsvg-convert.
"""
import math
import os
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SVG_DIR = os.path.join(ROOT, "assets", "svg")
CHAR_DIR = os.path.join(ROOT, "assets", "characters")
TEX_DIR = os.path.join(ROOT, "assets", "textures")

os.makedirs(SVG_DIR, exist_ok=True)
os.makedirs(CHAR_DIR, exist_ok=True)
os.makedirs(TEX_DIR, exist_ok=True)

INK = "#1a1618"
SVGS = {}

# ------------------------------------------------------------------------------
# 1. OLDMAN HEAD — 3/4 PERSPECTIVE FACING RIGHT (organic warm cream, fuller back-left hair)
# ------------------------------------------------------------------------------
SVGS["oldman_head.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="head34Clip">
      <path d="M 526 168
               C 720 166, 862 308, 860 506
               C 858 698, 718 844, 520 842
               C 324 840, 186 702, 184 508
               C 182 312, 330 170, 526 168 Z"/>
    </clipPath>
    <clipPath id="backHairClip">
      <path d="M 274 268
               C 184 268, 114 334, 118 418
               C 80 462, 82 544, 134 584
               C 142 642, 206 676, 264 646
               C 296 550, 298 370, 274 268 Z"/>
    </clipPath>
  </defs>

  <!-- Subtle Right/Far Temple Hair Tuft (smaller in 3/4 perspective) -->
  <path d="M 812 374
           C 862 366, 898 408, 886 462
           C 898 494, 882 544, 842 556
           C 828 500, 824 430, 812 374 Z"
        fill="#8e949e" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Main Organic 3/4 Warm-Cream Head -->
  <path d="M 526 168
           C 720 166, 862 308, 860 506
           C 858 698, 718 844, 520 842
           C 324 840, 186 702, 184 508
           C 182 312, 330 170, 526 168 Z"
        fill="#f5f0e6"/>

  <!-- Moody Nighttime Warm-Lit Cel-Shading (shadow on back-left & lower chin) -->
  <g clip-path="url(#head34Clip)">
    <path d="M 278 188
             C 246 410, 314 696, 560 784
             C 688 828, 790 796, 864 736
             L 864 890 L 140 890 L 140 160 Z"
          fill="{INK}" opacity="0.13"/>
    <!-- Warm Lamp Rim Highlight on Upper-Right Forehead -->
    <path d="M 564 206 C 674 216, 766 286, 810 388"
          fill="none" stroke="#fff7e6" stroke-width="28" stroke-linecap="round" opacity="0.72"/>
  </g>

  <!-- Head Ink Outline -->
  <path d="M 526 168
           C 720 166, 862 308, 860 506
           C 858 698, 718 844, 520 842
           C 324 840, 186 702, 184 508
           C 182 312, 330 170, 526 168 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Fuller Back-Left Grey Side Hair Overlapping Head Contour (3/4 depth) -->
  <path d="M 274 268
           C 184 268, 114 334, 118 418
           C 80 462, 82 544, 134 584
           C 142 642, 206 676, 264 646
           C 296 550, 298 370, 274 268 Z"
        fill="#969ca6" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <g clip-path="url(#backHairClip)">
    <path d="M 90 500 C 142 586, 212 618, 286 606 L 286 690 L 70 690 Z" fill="{INK}" opacity="0.16"/>
    <path d="M 146 346 C 184 316, 230 318, 256 344" fill="none" stroke="#cfd4dc" stroke-width="14" stroke-linecap="round" opacity="0.65"/>
  </g>
  <path d="M 144 452 C 180 436, 214 448, 232 476" fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>

  <!-- 3/4 Left Ear tucked cleanly against back-left hair -->
  <path d="M 262 492 C 202 486, 188 552, 212 598 C 232 634, 278 634, 296 598 C 306 566, 294 508, 262 492 Z"
        fill="#f5f0e6" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 254 532 C 232 542, 232 574, 252 586"
        fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round" opacity="0.55"/>
</svg>
'''

# ------------------------------------------------------------------------------
# 2. OLDMAN BODY — SOFT TEARDROP / OVAL 3/4 TORSO (ZERO SQUARE SHOULDERS)
# ------------------------------------------------------------------------------
SVGS["oldman_body.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <pattern id="woolWeave34" width="24" height="24" patternUnits="userSpaceOnUse">
      <rect width="24" height="24" fill="#636973"/>
      <path d="M 0 12 L 24 12 M 12 0 L 12 24" stroke="#535963" stroke-width="2.5" opacity="0.45"/>
      <path d="M 0 0 L 24 24 M 24 0 L 0 24" stroke="#787f8a" stroke-width="1.5" opacity="0.25"/>
    </pattern>
    <!-- Smooth Organic Teardrop / Egg Torso leaning gently right in 3/4 view -->
    <clipPath id="teardropClip">
      <path d="M 508 124
               C 632 128, 728 248, 772 454
               C 810 632, 782 818, 668 878
               C 582 922, 424 918, 336 868
               C 232 810, 214 646, 248 468
               C 286 266, 386 120, 508 124 Z"/>
    </clipPath>
    <clipPath id="bowtie34Clip">
      <path d="M 600 232
               C 542 188, 476 178, 464 214
               C 454 242, 462 276, 480 294
               C 500 312, 558 288, 600 262
               C 636 286, 686 306, 704 286
               C 718 266, 720 234, 708 210
               C 694 180, 642 192, 600 232 Z"/>
    </clipPath>
  </defs>

  <!-- Soft Teardrop White Shirt Base -->
  <path d="M 508 124
           C 632 128, 728 248, 772 454
           C 810 632, 782 818, 668 878
           C 582 922, 424 918, 336 868
           C 232 810, 214 646, 248 468
           C 286 266, 386 120, 508 124 Z"
        fill="#efe9df"/>

  <g clip-path="url(#teardropClip)">
    <!-- Textured Grey Wool Vest with 3/4 Right-Shifted V-Neck -->
    <path d="M 200 130
             L 480 130
             C 518 274, 566 362, 610 426
             C 644 360, 670 272, 688 130
             L 840 130 L 840 940 L 200 940 Z"
          fill="url(#woolWeave34)"/>

    <!-- Vest V-Neck & Curved 3/4 Center Placket -->
    <path d="M 480 130 C 518 274, 566 362, 610 426 C 644 360, 670 272, 688 130"
          fill="none" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M 610 426 C 626 588, 622 752, 600 912"
          fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>

    <!-- Vest Buttons Following 3/4 Belly Curve -->
    <circle cx="617" cy="524" r="14" fill="#2c282c" stroke="{INK}" stroke-width="6"/>
    <circle cx="619" cy="648" r="14" fill="#2c282c" stroke="{INK}" stroke-width="6"/>
    <circle cx="611" cy="772" r="14" fill="#2c282c" stroke="{INK}" stroke-width="6"/>

    <!-- Muted Brown Suspenders Following Teardrop 3/4 Curve -->
    <path d="M 402 156 C 362 396, 356 644, 388 896"
          fill="none" stroke="{INK}" stroke-width="54" stroke-linecap="round"/>
    <path d="M 402 156 C 362 396, 356 644, 388 896"
          fill="none" stroke="#61402e" stroke-width="32" stroke-linecap="round"/>

    <path d="M 692 178 C 724 410, 728 650, 700 886"
          fill="none" stroke="{INK}" stroke-width="50" stroke-linecap="round"/>
    <path d="M 692 178 C 724 410, 728 650, 700 886"
          fill="none" stroke="#61402e" stroke-width="28" stroke-linecap="round"/>

    <!-- Muted Brass Suspender Buckles -->
    <rect x="350" y="756" width="64" height="44" rx="10" fill="#caa046" stroke="{INK}" stroke-width="11"/>
    <line x1="364" y1="772" x2="400" y2="772" stroke="#f0d794" stroke-width="5" stroke-linecap="round"/>

    <rect x="670" y="752" width="58" height="42" rx="10" fill="#caa046" stroke="{INK}" stroke-width="11"/>
    <line x1="682" y1="768" x2="716" y2="768" stroke="#f0d794" stroke-width="5" stroke-linecap="round"/>

    <!-- Subtle Back-Left Cel-Shading for Warm Lamp Volume (15% opacity) -->
    <path d="M 358 140 C 316 420, 344 740, 560 852 C 660 896, 740 884, 800 842 L 800 940 L 200 940 L 200 130 Z"
          fill="{INK}" opacity="0.14"/>
  </g>

  <!-- Main Teardrop Torso Ink Outline -->
  <path d="M 508 124
           C 632 128, 728 248, 772 454
           C 810 632, 782 818, 668 878
           C 582 922, 424 918, 336 868
           C 232 810, 214 646, 248 468
           C 286 266, 386 120, 508 124 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- 3/4 Shirt Collar Flaps -->
  <path d="M 488 158 C 516 208, 554 234, 598 240 C 566 276, 514 286, 482 256 C 470 226, 474 186, 488 158 Z"
        fill="#f5f0e6" stroke="{INK}" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 678 164 C 660 208, 634 234, 600 240 C 626 272, 666 280, 688 252 C 696 226, 690 188, 678 164 Z"
        fill="#f5f0e6" stroke="{INK}" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- 3/4 Muted Crimson Bow Tie -->
  <path d="M 600 232
           C 542 188, 476 178, 464 214
           C 454 242, 462 276, 480 294
           C 500 312, 558 288, 600 262
           C 636 286, 686 306, 704 286
           C 718 266, 720 234, 708 210
           C 694 180, 642 192, 600 232 Z"
        fill="#a83232"/>
  <g clip-path="url(#bowtie34Clip)">
    <path d="M 450 258 C 534 284, 640 284, 720 252 L 720 330 L 450 330 Z" fill="{INK}" opacity="0.18"/>
    <path d="M 502 240 C 534 246, 560 248, 578 246" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.55"/>
    <path d="M 680 240 C 656 246, 636 248, 620 246" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.55"/>
  </g>
  <path d="M 600 232
           C 542 188, 476 178, 464 214
           C 454 242, 462 276, 480 294
           C 500 312, 558 288, 600 262
           C 636 286, 686 306, 704 286
           C 718 266, 720 234, 708 210
           C 694 180, 642 192, 600 232 Z"
        fill="none" stroke="{INK}" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 576 220 C 590 212, 610 212, 624 220 C 632 238, 632 258, 622 272 C 608 280, 592 280, 578 272 C 568 258, 568 238, 576 220 Z"
        fill="#b83a3a" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# ------------------------------------------------------------------------------
# 3-8. 3/4 PERSPECTIVE FACIAL LAYERS (Shifted right toward phone, natural foreshortening)
# ------------------------------------------------------------------------------
CHEEK_34_DEFS = '''
  <defs>
    <radialGradient id="cheek34Grad" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#e37c7c" stop-opacity="0.46"/>
      <stop offset="62%" stop-color="#e37c7c" stop-opacity="0.18"/>
      <stop offset="100%" stop-color="#e37c7c" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <!-- 3/4 Rosy Cheeks -->
  <ellipse cx="486" cy="592" rx="70" ry="46" fill="url(#cheek34Grad)"/>
  <ellipse cx="786" cy="586" rx="52" ry="40" fill="url(#cheek34Grad)"/>
'''

SVGS["eyes_open.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_34_DEFS}
  <!-- 3/4 Curved White Eyebrows -->
  <path d="M 466 436 C 504 398, 574 398, 604 424 C 610 440, 600 456, 584 454 C 552 440, 506 442, 478 460 C 462 462, 456 448, 466 436 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 792 436 C 764 402, 712 400, 686 424 C 680 440, 690 456, 704 454 C 730 440, 766 442, 786 458 C 800 460, 802 446, 792 436 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Near (Left) Eye in 3/4 -->
  <path d="M 552 480 C 578 480, 594 504, 592 536 C 590 568, 572 590, 548 588 C 522 586, 508 562, 510 532 C 512 502, 528 480, 552 480 Z"
        fill="{INK}"/>
  <circle cx="562" cy="512" r="13" fill="#ffffff"/>
  <circle cx="542" cy="552" r="6" fill="#ffffff" opacity="0.82"/>

  <!-- Far (Right) Eye foreshortened in 3/4 -->
  <path d="M 738 482 C 760 482, 774 506, 772 536 C 770 566, 754 586, 734 584 C 712 582, 700 560, 702 532 C 704 504, 718 482, 738 482 Z"
        fill="{INK}"/>
  <circle cx="746" cy="514" r="12" fill="#ffffff"/>
  <circle cx="728" cy="550" r="5" fill="#ffffff" opacity="0.82"/>
</svg>
'''

SVGS["eyes_happy.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_34_DEFS}
  <path d="M 466 422 C 506 382, 576 382, 606 410 C 612 426, 602 444, 584 442 C 552 426, 506 428, 478 446 C 462 448, 456 434, 466 422 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 792 424 C 764 388, 712 386, 686 412 C 680 428, 690 444, 704 442 C 730 428, 766 430, 786 446 C 800 448, 802 434, 792 424 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Warm 3/4 Smiling Arcs -->
  <path d="M 504 544 C 524 498, 580 498, 598 544"
        fill="none" stroke="{INK}" stroke-width="17" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 698 544 C 714 502, 760 502, 774 544"
        fill="none" stroke="{INK}" stroke-width="17" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

SVGS["eyes_closed.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_34_DEFS}
  <path d="M 466 448 C 504 412, 574 412, 604 436 C 610 452, 600 468, 584 466 C 552 452, 506 454, 478 472 C 462 474, 456 460, 466 448 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 792 448 C 764 414, 712 412, 686 436 C 680 452, 690 468, 704 466 C 730 452, 766 454, 786 470 C 800 472, 802 458, 792 448 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- 3/4 Closed Blink Eyelids -->
  <path d="M 504 534 C 532 554, 574 554, 600 534"
        fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 698 534 C 722 552, 756 552, 774 534"
        fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

SVGS["eyes_surprised.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_34_DEFS}
  <path d="M 464 398 C 504 348, 576 346, 606 382 C 612 400, 600 416, 584 412 C 552 394, 506 396, 478 422 C 462 424, 454 410, 464 398 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 794 400 C 766 352, 712 350, 686 384 C 680 400, 690 416, 704 412 C 730 396, 766 398, 786 420 C 800 422, 804 410, 794 400 Z"
        fill="#f7f4ee" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <ellipse cx="552" cy="534" rx="50" ry="62" fill="{INK}"/>
  <circle cx="564" cy="508" r="18" fill="#ffffff"/>
  <circle cx="538" cy="554" r="7" fill="#ffffff" opacity="0.85"/>

  <ellipse cx="738" cy="534" rx="42" ry="58" fill="{INK}"/>
  <circle cx="748" cy="510" r="15" fill="#ffffff"/>
  <circle cx="726" cy="552" r="6" fill="#ffffff" opacity="0.85"/>
</svg>
'''

SVGS["mouth_smile.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 564 656 C 606 704, 684 700, 720 650"
        fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 556 648 C 562 658, 568 664, 574 666" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.42"/>
</svg>
'''

SVGS["mouth_talk_open.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="mouth34Clip">
      <path d="M 570 648
               C 610 634, 676 634, 712 648
               C 724 686, 696 746, 642 746
               C 586 746, 558 686, 570 648 Z"/>
    </clipPath>
  </defs>
  <path d="M 570 648
           C 610 634, 676 634, 712 648
           C 724 686, 696 746, 642 746
           C 586 746, 558 686, 570 648 Z"
        fill="#38161e"/>
  <g clip-path="url(#mouth34Clip)">
    <path d="M 590 734 C 612 694, 674 694, 694 734 C 674 758, 610 758, 590 734 Z" fill="#df7785"/>
    <path d="M 590 640 C 622 650, 660 650, 692 640 L 692 658 C 660 666, 622 666, 590 658 Z" fill="#f5f0e6"/>
  </g>
  <path d="M 570 648
           C 610 634, 676 634, 712 648
           C 724 686, 696 746, 642 746
           C 586 746, 558 686, 570 648 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

SVGS["mouth_sad.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 578 692 C 612 656, 670 654, 702 688"
        fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# Circular organic hand matching nighttime warm cream
SVGS["oldman_hand.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">
  <defs>
    <clipPath id="handClip">
      <path d="M 128 32 C 184 30, 226 72, 224 128 C 222 184, 182 224, 128 224 C 72 224, 30 184, 32 128 C 34 72, 74 34, 128 32 Z"/>
    </clipPath>
  </defs>
  <path d="M 128 32 C 184 30, 226 72, 224 128 C 222 184, 182 224, 128 224 C 72 224, 30 184, 32 128 C 34 72, 74 34, 128 32 Z"
        fill="#f5f0e6"/>
  <g clip-path="url(#handClip)">
    <path d="M 206 58 C 216 126, 188 192, 124 210 C 82 220, 48 206, 28 186 L 56 244 L 244 244 L 244 48 Z"
          fill="{INK}" opacity="0.14"/>
  </g>
  <path d="M 128 32 C 184 30, 226 72, 224 128 C 222 184, 182 224, 128 224 C 72 224, 30 184, 32 128 C 34 72, 74 34, 128 32 Z"
        fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# ------------------------------------------------------------------------------
# 9. STYLIZED ORGANIC BLACK HAND HOLDING PHONE EDGE (2 layers: back cradle + front thumb)
# ------------------------------------------------------------------------------
SVGS["hand_phone_front.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <!-- Organic dark-ink thumb wrapping softly onto the lower-left bezel of the phone -->
  <path d="M 188 614
           C 172 544, 214 476, 272 478
           C 324 480, 344 532, 314 590
           C 294 630, 256 668, 224 700
           C 202 680, 192 648, 188 614 Z"
        fill="{INK}"/>
  <!-- Subtle warm rim edge along thumb curve so it reads crisply against dark phone bezel -->
  <path d="M 232 498 C 276 488, 316 516, 304 568"
        fill="none" stroke="#423a3f" stroke-width="10" stroke-linecap="round" opacity="0.65"/>

  <!-- Subtle dark fingertips peeking organically over the right phone edge (unified silhouette) -->
  <path d="M 790 420
           C 844 414, 864 456, 846 490
           C 868 518, 862 568, 834 592
           C 852 622, 838 672, 788 676
           L 786 420 Z"
        fill="{INK}"/>
  <path d="M 792 492 C 814 494, 830 492, 842 488" fill="none" stroke="#362f34" stroke-width="7" stroke-linecap="round"/>
  <path d="M 792 590 C 812 592, 824 590, 834 586" fill="none" stroke="#362f34" stroke-width="7" stroke-linecap="round"/>
</svg>
'''

SVGS["hand_phone_back.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <!-- Organic stylized dark-ink wrist, palm cradle, and curving stickman forearm behind the phone -->
  <path d="M 206 588
           C 188 676, 224 776, 302 824
           C 356 858, 398 916, 424 1024
           L 592 1024
           C 568 920, 566 842, 622 798
           C 716 742, 796 672, 818 552
           C 832 478, 814 416, 764 400
           L 246 530 Z"
        fill="{INK}"/>
</svg>
'''

# ------------------------------------------------------------------------------
# 10. WIFE PORTRAIT (cozy warm vintage palette matching nighttime room)
# ------------------------------------------------------------------------------
SVGS["wife_portrait.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <radialGradient id="portraitBg" cx="50%" cy="42%" r="62%">
      <stop offset="0%" stop-color="#f5ebda"/>
      <stop offset="65%" stop-color="#e3d2b6"/>
      <stop offset="100%" stop-color="#cfb896"/>
    </radialGradient>
    <radialGradient id="wifeCheek" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#e37c7c" stop-opacity="0.48"/>
      <stop offset="100%" stop-color="#e37c7c" stop-opacity="0"/>
    </radialGradient>
    <clipPath id="wifeHeadClip">
      <path d="M 512 240 C 646 238, 742 332, 740 462 C 738 594, 642 688, 512 688 C 382 688, 286 594, 284 462 C 282 332, 378 242, 512 240 Z"/>
    </clipPath>
    <clipPath id="cardiganClip">
      <path d="M 160 1024 C 174 824, 232 714, 364 686 L 660 686 C 792 714, 850 824, 864 1024 Z"/>
    </clipPath>
  </defs>

  <rect width="1024" height="1024" fill="url(#portraitBg)"/>

  <!-- Soft Botanical Corner Accents -->
  <g opacity="0.45">
    <circle cx="152" cy="176" r="24" fill="#c99c38"/>
    <circle cx="184" cy="196" r="22" fill="#c99c38"/>
    <circle cx="150" cy="218" r="22" fill="#c99c38"/>
    <circle cx="124" cy="196" r="22" fill="#c99c38"/>
    <circle cx="154" cy="196" r="14" fill="#f5ebda"/>

    <circle cx="870" cy="210" r="20" fill="#bd726e"/>
    <circle cx="898" cy="228" r="18" fill="#bd726e"/>
    <circle cx="868" cy="248" r="18" fill="#bd726e"/>
    <circle cx="844" cy="228" r="18" fill="#bd726e"/>
    <circle cx="870" cy="228" r="12" fill="#f5ebda"/>
  </g>

  <!-- Curly Silver-Grey Hair Volume + Top Bun -->
  <path d="M 512 108
           C 574 106, 622 146, 616 206
           C 696 208, 774 266, 782 346
           C 824 388, 822 466, 776 508
           C 784 566, 738 618, 676 604
           L 348 604
           C 286 618, 240 566, 248 508
           C 202 466, 200 388, 242 346
           C 250 266, 328 208, 408 206
           C 402 146, 450 110, 512 108 Z"
        fill="#bcc1cb" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 454 152 C 490 132, 540 134, 570 156" fill="none" stroke="#e4e7ee" stroke-width="14" stroke-linecap="round" opacity="0.75"/>

  <!-- Warm Mustard Cardigan & Muted Purple Blouse -->
  <path d="M 160 1024 C 174 824, 232 714, 364 686 L 660 686 C 792 714, 850 824, 864 1024 Z" fill="#cfa238"/>
  <g clip-path="url(#cardiganClip)">
    <path d="M 382 682 L 512 968 L 642 682 Z" fill="#6f5391" stroke="{INK}" stroke-width="12" stroke-linejoin="round"/>
    <path d="M 358 682 L 496 1024" fill="none" stroke="#b58926" stroke-width="26"/>
    <path d="M 666 682 L 528 1024" fill="none" stroke="#b58926" stroke-width="26"/>
    <circle cx="446" cy="836" r="15" fill="#5c3b1e" stroke="{INK}" stroke-width="7"/>
    <circle cx="478" cy="924" r="15" fill="#5c3b1e" stroke="{INK}" stroke-width="7"/>
    <path d="M 754 700 C 786 820, 800 940, 800 1024 L 880 1024 L 880 700 Z" fill="{INK}" opacity="0.14"/>
  </g>
  <path d="M 160 1024 C 174 824, 232 714, 364 686 L 660 686 C 792 714, 850 824, 864 1024"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Neck & Pearl Necklace -->
  <path d="M 464 646 L 464 720 C 492 738, 532 738, 560 720 L 560 646 Z"
        fill="#f5f0e6" stroke="{INK}" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>
  <g fill="#f7f4ee" stroke="{INK}" stroke-width="7">
    <circle cx="412" cy="708" r="15"/><circle cx="444" cy="734" r="16"/>
    <circle cx="478" cy="750" r="16"/><circle cx="512" cy="756" r="17"/>
    <circle cx="546" cy="750" r="16"/><circle cx="580" cy="734" r="16"/>
    <circle cx="612" cy="708" r="15"/>
  </g>

  <!-- Wife Head -->
  <path d="M 512 240 C 646 238, 742 332, 740 462 C 738 594, 642 688, 512 688 C 382 688, 286 594, 284 462 C 282 332, 378 242, 512 240 Z"
        fill="#f5f0e6"/>
  <g clip-path="url(#wifeHeadClip)">
    <path d="M 690 278 C 722 440, 672 604, 518 656 C 414 688, 326 648, 280 598 L 320 720 L 760 720 L 760 270 Z"
          fill="{INK}" opacity="0.12"/>
    <path d="M 276 418 C 318 398, 444 344, 512 268 C 460 228, 344 238, 276 340 Z"
          fill="#bcc1cb" stroke="{INK}" stroke-width="13" stroke-linejoin="round"/>
    <path d="M 748 418 C 706 398, 580 344, 512 268 C 564 228, 680 238, 748 340 Z"
          fill="#bcc1cb" stroke="{INK}" stroke-width="13" stroke-linejoin="round"/>
  </g>
  <path d="M 512 240 C 646 238, 742 332, 740 462 C 738 594, 642 688, 512 688 C 382 688, 286 594, 284 462 C 282 332, 378 242, 512 240 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <ellipse cx="384" cy="516" rx="52" ry="34" fill="url(#wifeCheek)"/>
  <ellipse cx="640" cy="516" rx="52" ry="34" fill="url(#wifeCheek)"/>
  <path d="M 382 470 C 402 430, 452 430, 470 470" fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round"/>
  <path d="M 554 470 C 572 430, 622 430, 642 470" fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round"/>
  <path d="M 448 548 C 482 596, 542 596, 576 548" fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round"/>
</svg>
'''

# ------------------------------------------------------------------------------
# 11. WALL CLOCK (vintage walnut rim, muted ivory dial, 6:00)
# ------------------------------------------------------------------------------
ticks_svg = []
for i in range(60):
    ang = math.radians(i * 6 - 90)
    is_hour = (i % 5 == 0)
    is_major = (i % 15 == 0)
    r_out = 368
    r_in = 316 if is_major else (332 if is_hour else 350)
    w = 13 if is_major else (9 if is_hour else 4)
    x1, y1 = 512 + math.cos(ang) * r_in, 512 + math.sin(ang) * r_in
    x2, y2 = 512 + math.cos(ang) * r_out, 512 + math.sin(ang) * r_out
    ticks_svg.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{INK}" stroke-width="{w}" stroke-linecap="round"/>')

SVGS["wall_clock.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="dialClip"><circle cx="512" cy="512" r="394"/></clipPath>
  </defs>
  <circle cx="512" cy="512" r="466" fill="#63422b" stroke="{INK}" stroke-width="16"/>
  <circle cx="512" cy="512" r="434" fill="none" stroke="#7d563a" stroke-width="14" opacity="0.55"/>
  <circle cx="512" cy="512" r="394" fill="#ebe3d5"/>
  <g clip-path="url(#dialClip)">
    <path d="M 118 512 A 394 394 0 0 1 906 512 A 394 340 0 0 0 118 512 Z" fill="{INK}" opacity="0.12"/>
  </g>
  <circle cx="512" cy="512" r="394" fill="none" stroke="{INK}" stroke-width="12"/>
  {"".join(ticks_svg)}
  <g font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="78" fill="{INK}" text-anchor="middle" dominant-baseline="central">
    <text x="512" y="256">12</text><text x="768" y="514">3</text>
    <text x="512" y="772">6</text><text x="256" y="514">9</text>
  </g>
  <path d="M 502 544 L 506 232 C 508 218, 516 218, 518 232 L 522 544 Z" fill="{INK}"/>
  <path d="M 498 480 L 502 706 C 506 720, 518 720, 522 706 L 526 480 Z" fill="{INK}"/>
  <circle cx="512" cy="512" r="24" fill="#c49a3c" stroke="{INK}" stroke-width="10"/>
</svg>
'''

# ------------------------------------------------------------------------------
# 12. PHONE SCREEN CALLING (modern moody warm-dark UI)
# ------------------------------------------------------------------------------
SVGS["phone_screen_calling.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1920">
  <defs>
    <radialGradient id="phoneGlow" cx="50%" cy="40%" r="55%">
      <stop offset="0%" stop-color="#332a1d" stop-opacity="0.78"/>
      <stop offset="60%" stop-color="#151924" stop-opacity="0.96"/>
      <stop offset="100%" stop-color="#0d1018" stop-opacity="1"/>
    </radialGradient>
    <linearGradient id="redBtnGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#e34444"/>
      <stop offset="100%" stop-color="#b52222"/>
    </linearGradient>
  </defs>
  <rect width="1080" height="1920" fill="url(#phoneGlow)"/>
  <text x="68" y="88" font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="48" fill="#e5e9f0">6:00</text>
  <g fill="#e5e9f0">
    <rect x="812" y="72" width="12" height="18" rx="3"/>
    <rect x="832" y="62" width="12" height="28" rx="3"/>
    <rect x="852" y="52" width="12" height="38" rx="3"/>
    <rect x="872" y="42" width="12" height="48" rx="3"/>
    <rect x="912" y="48" width="84" height="40" rx="8" fill="none" stroke="#e5e9f0" stroke-width="5"/>
    <rect x="920" y="56" width="58" height="24" rx="4" fill="#63cf72"/>
    <rect x="1000" y="60" width="8" height="16" rx="2"/>
  </g>
  <circle cx="540" cy="790" r="286" fill="none" stroke="#f0c13c" stroke-width="7" opacity="0.55"/>
  <circle cx="540" cy="790" r="342" fill="none" stroke="#f0c13c" stroke-width="5" opacity="0.28"/>
  <circle cx="540" cy="790" r="398" fill="none" stroke="#f0c13c" stroke-width="4" opacity="0.12"/>
  <circle cx="540" cy="790" r="244" fill="#e8dac2" stroke="#f0c13c" stroke-width="14"/>
  <circle cx="540" cy="1648" r="126" fill="#090b10" opacity="0.55"/>
  <circle cx="540" cy="1636" r="126" fill="url(#redBtnGrad)" stroke="{INK}" stroke-width="8"/>
  <path d="M 454 1624 C 498 1582, 582 1582, 626 1624 C 638 1636, 636 1656, 620 1662 L 592 1670 C 580 1672, 570 1664, 568 1652 L 564 1634 C 548 1628, 532 1628, 516 1634 L 512 1652 C 510 1664, 500 1672, 488 1670 L 460 1662 C 444 1656, 442 1636, 454 1624 Z"
        fill="#ffffff"/>
</svg>
'''

# ------------------------------------------------------------------------------
# 13. MUTED WARM-GREY / CREAM WALLPAPER (sophisticated low-saturation nocturnal wall)
# ------------------------------------------------------------------------------
SVGS["wallpaper_pattern.svg"] = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <rect width="512" height="512" fill="#cfc6b8"/>
  <g fill="#c3b9aa" opacity="0.72">
    <rect x="0" y="0" width="32" height="512"/>
    <rect x="128" y="0" width="32" height="512"/>
    <rect x="256" y="0" width="32" height="512"/>
    <rect x="384" y="0" width="32" height="512"/>
  </g>
  <g fill="none" stroke="#b3a796" stroke-width="3.5" opacity="0.75">
    <path d="M 80 64 L 104 96 L 80 128 L 56 96 Z"/>
    <path d="M 336 64 L 360 96 L 336 128 L 312 96 Z"/>
    <path d="M 208 192 L 232 224 L 208 256 L 184 224 Z"/>
    <path d="M 464 192 L 488 224 L 464 256 L 440 224 Z"/>
    <path d="M 80 320 L 104 352 L 80 384 L 56 352 Z"/>
    <path d="M 336 320 L 360 352 L 336 384 L 312 352 Z"/>
    <path d="M 208 448 L 232 480 L 208 512 L 184 480 Z"/>
    <path d="M 464 448 L 488 480 L 464 512 L 440 480 Z"/>
  </g>
  <g fill="#b8ac9b" opacity="0.82">
    <circle cx="80" cy="96" r="7"/><circle cx="336" cy="96" r="7"/>
    <circle cx="208" cy="224" r="7"/><circle cx="464" cy="224" r="7"/>
    <circle cx="80" cy="352" r="7"/><circle cx="336" cy="352" r="7"/>
    <circle cx="208" cy="480" r="7"/><circle cx="464" cy="480" r="7"/>
  </g>
</svg>
'''

# ------------------------------------------------------------------------------
# 14. MUTED WALNUT / OAK WOOD PLANKS (subtle matte grain for #7a5236 furniture & floor)
# ------------------------------------------------------------------------------
plank_paths = []
plank_colors = ["#805a3e", "#765137", "#876043", "#7a553a", "#835c40", "#734e34", "#815b3f", "#785339"]
for idx in range(8):
    y0 = idx * 128
    col = plank_colors[idx]
    plank_paths.append(f'<rect x="0" y="{y0}" width="1024" height="128" fill="{col}"/>')
    for g in range(5):
        gy = y0 + 18 + g * 24
        amp = 5 + (g % 3) * 3.5
        plank_paths.append(
            f'<path d="M 0 {gy} C 256 {gy - amp}, 512 {gy + amp}, 768 {gy - amp * 0.6:.1f} C 896 {gy + amp * 0.5:.1f}, 960 {gy}, 1024 {gy}" '
            f'fill="none" stroke="#4d321f" stroke-width="{3 + (g % 2) * 2}" opacity="0.20"/>'
        )
    plank_paths.append(f'<line x1="0" y1="{y0}" x2="1024" y2="{y0}" stroke="#3d2717" stroke-width="4" opacity="0.55"/>')
    vx = ((idx * 347) + 180) % 900 + 60
    plank_paths.append(f'<line x1="{vx}" y1="{y0}" x2="{vx}" y2="{y0 + 128}" stroke="#3d2717" stroke-width="4" opacity="0.50"/>')

SVGS["wood_planks.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  {"".join(plank_paths)}
</svg>
'''

CHAR_FILES = {
    "oldman_head.svg", "oldman_body.svg", "oldman_hand.svg",
    "eyes_open.svg", "eyes_happy.svg", "eyes_closed.svg", "eyes_surprised.svg",
    "mouth_smile.svg", "mouth_talk_open.svg", "mouth_sad.svg",
    "wife_portrait.svg", "hand_phone_front.svg", "hand_phone_back.svg",
}

for filename, content in SVGS.items():
    svg_path = os.path.join(SVG_DIR, filename)
    with open(svg_path, "w", encoding="utf-8") as f:
        f.write(content)

    out_dir = CHAR_DIR if filename in CHAR_FILES else TEX_DIR
    png_name = filename.replace(".svg", ".png")
    png_path = os.path.join(out_dir, png_name)

    if filename == "phone_screen_calling.svg":
        w, h = "1080", "1920"
    else:
        w, h = "2048", "2048"

    subprocess.run(["rsvg-convert", "-w", w, "-h", h, "-o", png_path, svg_path], check=True)
    print(f"Rendered {filename} -> {os.path.relpath(png_path, ROOT)} ({w}x{h})")
