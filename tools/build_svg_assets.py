#!/usr/bin/env python3
"""Generates all high-resolution modular SVG illustrations matching the reference video 1:1
and renders them to antialiased PNGs via rsvg-convert.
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

INK = "#1e1718"
SVGS = {}

# ==============================================================================
# 1. OLD MAN (Oversized warm-cream round head, flush grey side hair, bean torso
#    with white button shirt, big crimson bow tie, brown suspenders, grey trousers)
# ==============================================================================
SVGS["oldman_head.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="omHeadClip">
      <path d="M 520 144
               C 728 142, 874 286, 872 496
               C 870 704, 720 854, 512 852
               C 304 850, 154 704, 152 496
               C 150 288, 312 146, 520 144 Z"/>
    </clipPath>
  </defs>

  <!-- Flush Left Crescent Grey Hair (matching reference) -->
  <path d="M 206 340
           C 138 386, 114 476, 134 568
           C 150 618, 186 646, 224 636
           C 202 544, 198 430, 206 340 Z"
        fill="#a8adb5" stroke="{INK}" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/>
  <!-- Subtle Far-Right Grey Hair Edge -->
  <path d="M 838 380
           C 882 418, 892 494, 868 564
           C 856 592, 836 604, 822 596 Z"
        fill="#9a9fa8" stroke="{INK}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Oversized Warm Cream Round Head -->
  <path d="M 520 144
           C 728 142, 874 286, 872 496
           C 870 704, 720 854, 512 852
           C 304 850, 154 704, 152 496
           C 150 288, 312 146, 520 144 Z"
        fill="#faf4e6"/>

  <!-- Subtle Inner Shading + Warm Top-Right Lamp Rim -->
  <g clip-path="url(#omHeadClip)">
    <path d="M 218 190
             C 188 430, 260 720, 540 806
             C 686 848, 796 812, 876 742
             L 880 900 L 120 900 L 120 160 Z"
          fill="{INK}" opacity="0.09"/>
    <path d="M 554 186 C 680 198, 782 276, 824 388"
          fill="none" stroke="#ffffff" stroke-width="26" stroke-linecap="round" opacity="0.65"/>
  </g>

  <!-- Thick Hand-Inked Outline -->
  <path d="M 520 144
           C 728 142, 874 286, 872 496
           C 870 704, 720 854, 512 852
           C 304 850, 154 704, 152 496
           C 150 288, 312 146, 520 144 Z"
        fill="none" stroke="{INK}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

SVGS["oldman_body.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="omBeanClip">
      <path d="M 512 118
               C 656 122, 756 266, 786 508
               C 812 720, 744 892, 516 898
               C 288 904, 218 726, 240 508
               C 264 268, 368 114, 512 118 Z"/>
    </clipPath>
    <clipPath id="omBowClip">
      <path d="M 556 226
               C 492 174, 412 152, 396 196
               C 384 232, 390 278, 412 308
               C 436 336, 504 300, 556 264
               C 608 300, 672 332, 696 304
               C 716 276, 720 230, 706 194
               C 690 152, 618 174, 556 226 Z"/>
    </clipPath>
  </defs>

  <!-- Plump Bean Torso Base: Warm Off-White Button Shirt -->
  <path d="M 512 118
           C 656 122, 756 266, 786 508
           C 812 720, 744 892, 516 898
           C 288 904, 218 726, 240 508
           C 264 268, 368 114, 512 118 Z"
        fill="#f0ebe0"/>

  <g clip-path="url(#omBeanClip)">
    <!-- Shirt Center Seam & Small Round Buttons -->
    <path d="M 564 250 C 574 420, 576 560, 570 676" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.55"/>
    <circle cx="596" cy="462" r="14" fill="#faf6ee" stroke="{INK}" stroke-width="7"/>
    <circle cx="598" cy="566" r="14" fill="#faf6ee" stroke="{INK}" stroke-width="7"/>

    <!-- High-Waisted Rounded Grey Trousers at Bottom of Bean -->
    <path d="M 210 662 C 380 704, 650 704, 830 656 L 840 940 L 200 940 Z"
          fill="#7d8187" stroke="{INK}" stroke-width="14" stroke-linejoin="round"/>
    <!-- Subtle Trouser Fly & Pocket Seams -->
    <path d="M 556 690 C 562 762, 560 830, 552 894" fill="none" stroke="{INK}" stroke-width="8" opacity="0.55"/>
    <path d="M 284 720 C 330 756, 386 764, 424 756" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.45"/>
    <path d="M 744 716 C 708 750, 666 760, 634 754" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.45"/>

    <!-- Brown Leather Suspenders with Leather Y-Clips -->
    <path d="M 414 146 C 398 340, 396 520, 408 666" fill="none" stroke="{INK}" stroke-width="64" stroke-linecap="round"/>
    <path d="M 414 146 C 398 340, 396 520, 408 666" fill="none" stroke="#805336" stroke-width="40" stroke-linecap="round"/>
    <rect x="378" y="424" width="58" height="30" rx="6" fill="#c9a252" stroke="{INK}" stroke-width="8"/>
    <!-- Suspender Y-Tab & Buttons -->
    <path d="M 380 654 L 408 608 L 438 654 L 444 704 L 418 704 L 408 668 L 398 704 L 372 704 Z"
          fill="#633e26" stroke="{INK}" stroke-width="9" stroke-linejoin="round"/>
    <circle cx="386" cy="704" r="14" fill="#ece6da" stroke="{INK}" stroke-width="7"/>
    <circle cx="432" cy="704" r="14" fill="#ece6da" stroke="{INK}" stroke-width="7"/>

    <!-- Far-Right Suspender -->
    <path d="M 678 164 C 712 356, 720 526, 706 664" fill="none" stroke="{INK}" stroke-width="58" stroke-linecap="round"/>
    <path d="M 678 164 C 712 356, 720 526, 706 664" fill="none" stroke="#805336" stroke-width="34" stroke-linecap="round"/>
    <rect x="684" y="424" width="48" height="28" rx="6" fill="#c9a252" stroke="{INK}" stroke-width="8"/>
    <circle cx="694" cy="698" r="13" fill="#ece6da" stroke="{INK}" stroke-width="7"/>

    <!-- Subtle Back-Left Cel-Shading -->
    <path d="M 332 130 C 296 420, 324 740, 560 856 C 680 900, 760 880, 810 830 L 820 940 L 190 940 L 190 120 Z"
          fill="{INK}" opacity="0.12"/>
  </g>

  <!-- Main Bean Torso Thick Outline -->
  <path d="M 512 118
           C 656 122, 756 266, 786 508
           C 812 720, 744 892, 516 898
           C 288 904, 218 726, 240 508
           C 264 268, 368 114, 512 118 Z"
        fill="none" stroke="{INK}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- White Shirt Collar Triangles -->
  <path d="M 436 140 C 464 196, 506 226, 554 232 C 516 270, 456 276, 424 242 C 412 208, 418 168, 436 140 Z"
        fill="#faf6ee" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 664 148 C 642 198, 606 226, 556 232 C 588 268, 642 276, 672 244 C 682 214, 676 174, 664 148 Z"
        fill="#faf6ee" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Oversized Plush Deep-Crimson Bow Tie (iconic reference detail!) -->
  <path d="M 556 226
           C 492 174, 412 152, 396 196
           C 384 232, 390 278, 412 308
           C 436 336, 504 300, 556 264
           C 608 300, 672 332, 696 304
           C 716 276, 720 230, 706 194
           C 690 152, 618 174, 556 226 Z"
        fill="#961e28"/>
  <g clip-path="url(#omBowClip)">
    <path d="M 380 264 C 488 300, 622 300, 724 256 L 724 344 L 380 344 Z" fill="{INK}" opacity="0.22"/>
    <path d="M 442 238 C 476 248, 508 250, 530 246" fill="none" stroke="{INK}" stroke-width="11" stroke-linecap="round" opacity="0.55"/>
    <path d="M 664 238 C 632 248, 600 250, 578 246" fill="none" stroke="{INK}" stroke-width="11" stroke-linecap="round" opacity="0.55"/>
  </g>
  <path d="M 556 226
           C 492 174, 412 152, 396 196
           C 384 232, 390 278, 412 308
           C 436 336, 504 300, 556 264
           C 608 300, 672 332, 696 304
           C 716 276, 720 230, 706 194
           C 690 152, 618 174, 556 226 Z"
        fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 526 210 C 544 198, 568 198, 586 210 C 594 234, 594 260, 582 280 C 566 290, 546 290, 530 280 C 518 260, 518 234, 526 210 Z"
        fill="#a82430" stroke="{INK}" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# Old Man Face Features (exact reference: forehead lines, hatched bushy eyebrows, dot eyes + crow's feet)
OM_FOREHEAD_AND_BROWS = f'''
  <!-- Two Gentle Forehead Wrinkles -->
  <path d="M 488 262 C 538 252, 596 254, 636 266" fill="none" stroke="#a69c8e" stroke-width="8" stroke-linecap="round"/>
  <path d="M 454 294 C 524 282, 614 284, 668 298" fill="none" stroke="#a69c8e" stroke-width="8" stroke-linecap="round"/>

  <!-- Left Bushy Hatched White Eyebrow -->
  <path d="M 382 378 C 406 328, 496 322, 528 364 C 538 386, 522 408, 494 406 C 454 402, 414 406, 392 406 C 374 404, 372 390, 382 378 Z"
        fill="#f2ece0" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <g stroke="#b8aea0" stroke-width="6" stroke-linecap="round">
    <line x1="418" y1="354" x2="412" y2="394"/><line x1="444" y1="348" x2="438" y2="394"/>
    <line x1="470" y1="348" x2="466" y2="394"/><line x1="496" y1="354" x2="492" y2="394"/>
  </g>

  <!-- Right Bushy Hatched White Eyebrow -->
  <path d="M 738 384 C 714 334, 632 328, 602 366 C 594 388, 608 408, 634 408 C 670 404, 706 408, 728 408 C 744 406, 746 394, 738 384 Z"
        fill="#f2ece0" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <g stroke="#b8aea0" stroke-width="6" stroke-linecap="round">
    <line x1="636" y1="356" x2="638" y2="396"/><line x1="662" y1="350" x2="664" y2="396"/>
    <line x1="688" y1="352" x2="690" y2="396"/><line x1="712" y1="360" x2="714" y2="396"/>
  </g>
'''

CROWS_FEET = f'''
  <!-- Subtle Crow's-Feet Wrinkles on Outer Eye Corners -->
  <path d="M 366 516 L 398 528 M 366 550 L 398 544" fill="none" stroke="#9e9588" stroke-width="8" stroke-linecap="round"/>
  <path d="M 754 522 L 724 532 M 754 554 L 724 548" fill="none" stroke="#9e9588" stroke-width="8" stroke-linecap="round"/>
'''

SVGS["eyes_open.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{OM_FOREHEAD_AND_BROWS}
{CROWS_FEET}
  <!-- Classic Solid Round Black Dot Eyes -->
  <ellipse cx="468" cy="534" rx="34" ry="38" fill="{INK}"/>
  <ellipse cx="662" cy="538" rx="32" ry="37" fill="{INK}"/>
</svg>
'''

SVGS["eyes_happy.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{OM_FOREHEAD_AND_BROWS}
{CROWS_FEET}
  <!-- Warm Tender Closed Happy Arcs (^ ^) -->
  <path d="M 424 548 C 446 502, 492 502, 514 548" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 618 552 C 638 506, 682 506, 704 552" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
</svg>
'''

SVGS["eyes_closed.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{OM_FOREHEAD_AND_BROWS}
{CROWS_FEET}
  <!-- Relaxed Mid-Blink Horizontal Lines (exact reference sec_03 blink) -->
  <path d="M 424 536 C 452 544, 486 544, 512 536" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 620 540 C 646 548, 678 548, 702 540" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
</svg>
'''

SVGS["eyes_surprised.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{OM_FOREHEAD_AND_BROWS}
{CROWS_FEET}
  <ellipse cx="468" cy="534" rx="44" ry="50" fill="{INK}"/>
  <circle cx="456" cy="516" r="12" fill="#ffffff"/>
  <ellipse cx="662" cy="538" rx="42" ry="48" fill="{INK}"/>
  <circle cx="650" cy="520" r="12" fill="#ffffff"/>
</svg>
'''

SVGS["mouth_smile.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 526 638 C 548 678, 592 678, 616 640" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
</svg>
'''

SVGS["mouth_talk_open.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 522 634 C 552 622, 592 622, 620 634 C 626 672, 602 710, 570 710 C 538 710, 516 672, 522 634 Z"
        fill="#3a161e" stroke="{INK}" stroke-width="15" stroke-linejoin="round"/>
  <path d="M 544 698 C 558 676, 584 676, 598 698 Z" fill="#e07484"/>
</svg>
'''

SVGS["mouth_sad.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 532 672 C 556 644, 588 644, 612 672" fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round"/>
</svg>
'''

# Solid Dark Charcoal Round Hand (exact match to reference stickman hands!)
SVGS["oldman_hand.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">
  <circle cx="128" cy="128" r="108" fill="{INK}"/>
</svg>
'''

# ==============================================================================
# 2. THE WIFE CHARACTER (Sunny Flashback Full-Body 2D Rig — exact match to sec_08/10/11!)
# ==============================================================================
SVGS["wife_head.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="wifeFullHeadClip">
      <path d="M 512 246 C 696 244, 834 378, 832 560 C 830 742, 692 874, 512 874 C 332 874, 194 742, 192 560 C 190 378, 328 248, 512 246 Z"/>
    </clipPath>
  </defs>

  <!-- Lush Curly Silver-Grey Hair Halo with Spiral Swirls -->
  <path d="M 512 88
           C 580 86, 634 114, 666 154
           C 736 144, 816 192, 834 268
           C 902 308, 932 394, 896 472
           C 938 536, 916 640, 846 672
           C 824 720, 766 742, 712 716
           L 312 716
           C 258 742, 200 720, 178 672
           C 108 640, 86 536, 128 472
           C 92 394, 122 308, 190 268
           C 208 192, 288 144, 358 154
           C 390 114, 444 90, 512 88 Z"
        fill="#bcc2cc" stroke="{INK}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Hand-Drawn Grey Hair Curl Swirls -->
  <g fill="none" stroke="#8d94a0" stroke-width="11" stroke-linecap="round" opacity="0.82">
    <path d="M 464 156 C 482 126, 536 126, 548 156 C 556 176, 532 194, 512 184"/>
    <path d="M 332 198 C 358 176, 404 186, 408 214 C 410 232, 386 244, 370 232"/>
    <path d="M 626 196 C 656 176, 700 190, 698 220 C 696 238, 672 246, 658 232"/>
    <path d="M 192 318 C 218 294, 254 310, 248 342 C 242 362, 214 366, 204 348"/>
    <path d="M 792 316 C 824 298, 856 322, 844 354 C 836 372, 808 370, 800 350"/>
    <path d="M 156 508 C 176 488, 204 504, 196 534"/>
    <path d="M 852 508 C 874 494, 892 520, 878 548"/>
  </g>

  <!-- Main Oversized White Round Head -->
  <path d="M 512 246 C 696 244, 834 378, 832 560 C 830 742, 692 874, 512 874 C 332 874, 194 742, 192 560 C 190 378, 328 248, 512 246 Z"
        fill="#faf7f2"/>

  <g clip-path="url(#wifeFullHeadClip)">
    <path d="M 762 288 C 804 496, 742 746, 516 824 C 378 866, 256 814, 190 744 L 240 920 L 880 920 L 880 260 Z"
          fill="{INK}" opacity="0.09"/>
    <!-- Soft Curly Bangs Framing Forehead -->
    <path d="M 178 446 C 228 408, 304 336, 376 292 C 446 270, 560 270, 646 292 C 720 338, 796 408, 846 446 L 846 220 L 178 220 Z"
          fill="#bcc2cc" stroke="{INK}" stroke-width="18" stroke-linejoin="round"/>
  </g>

  <path d="M 512 246 C 696 244, 834 378, 832 560 C 830 742, 692 874, 512 874 C 332 874, 194 742, 192 560 C 190 378, 328 248, 512 246 Z"
        fill="none" stroke="{INK}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

SVGS["wife_body.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <pattern id="ribbedKnit" width="22" height="22" patternUnits="userSpaceOnUse">
      <rect width="22" height="22" fill="#e0b226"/>
      <line x1="11" y1="0" x2="11" y2="22" stroke="#c79914" stroke-width="3.5" opacity="0.55"/>
    </pattern>
    <clipPath id="wifeTorsoClip">
      <path d="M 512 110
               C 662 114, 772 288, 796 544
               C 816 764, 728 906, 512 906
               C 296 906, 208 764, 228 544
               C 252 288, 362 110, 512 110 Z"/>
    </clipPath>
  </defs>

  <!-- Purple Blouse Base -->
  <path d="M 512 110
           C 662 114, 772 288, 796 544
           C 816 764, 728 906, 512 906
           C 296 906, 208 764, 228 544
           C 252 288, 362 110, 512 110 Z"
        fill="#8c5c91"/>

  <g clip-path="url(#wifeTorsoClip)">
    <!-- White Top Collar Button on Purple Blouse -->
    <circle cx="486" cy="242" r="20" fill="#faf6ee" stroke="{INK}" stroke-width="10"/>

    <!-- Left Ribbed Yellow Cardigan Panel -->
    <path d="M 190 100 L 424 100 C 440 340, 456 600, 474 872 L 190 820 Z"
          fill="url(#ribbedKnit)" stroke="{INK}" stroke-width="14" stroke-linejoin="round"/>
    <!-- Left Patch Pocket -->
    <path d="M 248 634 L 368 656 L 358 770 L 238 746 Z"
          fill="#d9a91c" stroke="{INK}" stroke-width="12" stroke-linejoin="round"/>

    <!-- Right Ribbed Yellow Cardigan Panel -->
    <path d="M 834 100 L 600 100 C 584 340, 568 600, 550 872 L 834 820 Z"
          fill="url(#ribbedKnit)" stroke="{INK}" stroke-width="14" stroke-linejoin="round"/>
    <!-- Right Patch Pocket -->
    <path d="M 776 634 L 656 656 L 666 770 L 786 746 Z"
          fill="#d9a91c" stroke="{INK}" stroke-width="12" stroke-linejoin="round"/>

    <!-- 3 White Cardigan Buttons along Right Placket -->
    <circle cx="592" cy="496" r="18" fill="#faf6ee" stroke="{INK}" stroke-width="9"/>
    <circle cx="584" cy="596" r="18" fill="#faf6ee" stroke="{INK}" stroke-width="9"/>
    <circle cx="576" cy="696" r="18" fill="#faf6ee" stroke="{INK}" stroke-width="9"/>

    <!-- Subtle Bottom-Right Cel Shadow -->
    <path d="M 744 180 C 770 460, 740 760, 512 856 C 360 900, 260 860, 210 810 L 200 940 L 840 940 L 840 160 Z"
          fill="{INK}" opacity="0.12"/>
  </g>

  <!-- Main Thick Ink Outline -->
  <path d="M 512 110
           C 662 114, 772 288, 796 544
           C 816 764, 728 906, 512 906
           C 296 906, 208 764, 228 544
           C 252 288, 362 110, 512 110 Z"
        fill="none" stroke="{INK}" stroke-width="24" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

WIFE_CHEEKS = '''
  <defs>
    <radialGradient id="wCheek" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#f28c92" stop-opacity="0.45"/>
      <stop offset="100%" stop-color="#f28c92" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <ellipse cx="348" cy="642" rx="68" ry="44" fill="url(#wCheek)"/>
  <ellipse cx="676" cy="642" rx="68" ry="44" fill="url(#wCheek)"/>
'''

SVGS["wife_eyes_open.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{WIFE_CHEEKS}
  <path d="M 386 462 C 414 432, 462 432, 488 456" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 536 456 C 562 432, 610 432, 638 462" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <ellipse cx="436" cy="566" rx="34" ry="40" fill="{INK}"/>
  <ellipse cx="588" cy="566" rx="34" ry="40" fill="{INK}"/>
</svg>
'''

SVGS["wife_eyes_happy.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{WIFE_CHEEKS}
  <path d="M 386 448 C 414 418, 462 418, 488 442" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 536 442 C 562 418, 610 418, 638 448" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 382 578 C 406 524, 468 524, 492 578" fill="none" stroke="{INK}" stroke-width="19" stroke-linecap="round"/>
  <path d="M 532 578 C 556 524, 618 524, 642 578" fill="none" stroke="{INK}" stroke-width="19" stroke-linecap="round"/>
</svg>
'''

SVGS["wife_eyes_closed.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{WIFE_CHEEKS}
  <path d="M 386 472 C 414 446, 462 446, 488 468" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 536 468 C 562 446, 610 446, 638 472" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 386 568 C 418 584, 456 584, 486 568" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <path d="M 538 568 C 568 584, 606 584, 638 568" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
</svg>
'''

SVGS["wife_mouth_smile.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 454 672 C 484 714, 540 714, 570 672" fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
</svg>
'''

SVGS["wife_mouth_talk.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="wMouthClip">
      <path d="M 432 664 C 482 652, 542 652, 592 664 C 588 730, 558 764, 512 764 C 466 764, 436 730, 432 664 Z"/>
    </clipPath>
  </defs>
  <path d="M 432 664 C 482 652, 542 652, 592 664 C 588 730, 558 764, 512 764 C 466 764, 436 730, 432 664 Z"
        fill="#3a161e"/>
  <g clip-path="url(#wMouthClip)">
    <rect x="430" y="654" width="164" height="32" fill="#ffffff"/>
    <path d="M 462 752 C 486 716, 538 716, 562 752 Z" fill="#e67382"/>
  </g>
  <path d="M 432 664 C 482 652, 542 652, 592 664 C 588 730, 558 764, 512 764 C 466 764, 436 730, 432 664 Z"
        fill="none" stroke="{INK}" stroke-width="15" stroke-linejoin="round"/>
</svg>
'''

# ==============================================================================
# 3. WIFE FRAMED PORTRAIT (exact sec_05 match: light sky-blue bg, curly grey hair,
#    laughing mouth, purple shirt, yellow cardigan + BLACK MOURNING RIBBON!)
# ==============================================================================
SVGS["wife_portrait.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <radialGradient id="portBlueBg" cx="50%" cy="45%" r="65%">
      <stop offset="0%" stop-color="#dfeef5"/>
      <stop offset="100%" stop-color="#b5d0de"/>
    </radialGradient>
  </defs>
  <rect width="1024" height="1024" fill="url(#portBlueBg)"/>

  <!-- Curly Silver-Grey Hair Halo -->
  <path d="M 512 114
           C 574 112, 622 138, 646 174
           C 708 166, 774 210, 788 278
           C 844 316, 868 394, 836 462
           C 866 516, 846 604, 788 632
           L 236 632
           C 178 604, 158 516, 188 462
           C 156 394, 180 316, 236 278
           C 250 210, 316 166, 378 174
           C 402 138, 450 116, 512 114 Z"
        fill="#bcc2cc" stroke="{INK}" stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Yellow Cardigan & Purple Blouse Shoulders -->
  <path d="M 110 1024 C 132 800, 214 686, 368 666 L 656 666 C 810 686, 892 800, 914 1024 Z"
        fill="#e0b226" stroke="{INK}" stroke-width="20" stroke-linejoin="round"/>
  <path d="M 382 666 L 512 968 L 642 666 Z" fill="#8b5c91" stroke="{INK}" stroke-width="16" stroke-linejoin="round"/>

  <!-- White Round Face -->
  <circle cx="512" cy="482" r="244" fill="#faf7f2" stroke="{INK}" stroke-width="20"/>
  <!-- Happy Arched Eyebrows & Joyful ^ ^ Eyes -->
  <path d="M 416 404 C 438 380, 474 380, 492 400" fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round"/>
  <path d="M 532 400 C 550 380, 586 380, 608 404" fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round"/>
  <path d="M 408 486 C 428 442, 474 442, 492 486" fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round"/>
  <path d="M 532 486 C 550 442, 596 442, 616 486" fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round"/>
  <!-- Laughing Open Smile -->
  <path d="M 454 550 C 492 542, 532 542, 570 550 C 566 606, 544 634, 512 634 C 480 634, 458 606, 454 550 Z"
        fill="#3a161e" stroke="{INK}" stroke-width="14" stroke-linejoin="round"/>
  <path d="M 480 622 C 498 600, 526 600, 544 622 Z" fill="#e67382"/>

  <!-- Poignant Black Diagonal Mourning Ribbon in Bottom-Right Corner (exact sec_05 detail!) -->
  <polygon points="736,1024 1024,736 1024,846 846,1024" fill="#171416"/>
</svg>
'''

# ==============================================================================
# 4. WALL ART PRINTS, THERMOSTAT DIAL, WALL CLOCKS (6:00 & 4:20)
# ==============================================================================
SVGS["art_fern.svg"] = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 640">
  <rect width="512" height="640" fill="#ebe4d6"/>
  <path d="M 256 540 L 256 110" fill="none" stroke="#3d6b47" stroke-width="12" stroke-linecap="round"/>
  <g fill="#467a52">
    <ellipse cx="212" cy="444" rx="52" ry="18" transform="rotate(24 212 444)"/>
    <ellipse cx="300" cy="444" rx="52" ry="18" transform="rotate(-24 300 444)"/>
    <ellipse cx="206" cy="368" rx="58" ry="18" transform="rotate(26 206 368)"/>
    <ellipse cx="306" cy="368" rx="58" ry="18" transform="rotate(-26 306 368)"/>
    <ellipse cx="210" cy="292" rx="52" ry="17" transform="rotate(28 210 292)"/>
    <ellipse cx="302" cy="292" rx="52" ry="17" transform="rotate(-28 302 292)"/>
    <ellipse cx="220" cy="222" rx="40" ry="15" transform="rotate(30 220 222)"/>
    <ellipse cx="292" cy="222" rx="40" ry="15" transform="rotate(-30 292 222)"/>
    <ellipse cx="232" cy="160" rx="28" ry="12" transform="rotate(34 232 160)"/>
    <ellipse cx="280" cy="160" rx="28" ry="12" transform="rotate(-34 280 160)"/>
    <ellipse cx="256" cy="112" rx="14" ry="30"/>
  </g>
</svg>
'''

SVGS["art_hills.svg"] = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 512">
  <rect width="640" height="512" fill="#e6dcc8"/>
  <circle cx="476" cy="204" r="76" fill="#c95a3c"/>
  <path d="M 0 384 C 130 264, 270 274, 410 384 L 410 512 L 0 512 Z" fill="#3a6b4c"/>
  <path d="M 240 404 C 380 284, 520 294, 640 374 L 640 512 L 240 512 Z" fill="#2b523b"/>
</svg>
'''

SVGS["thermostat_dial.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <circle cx="256" cy="256" r="228" fill="#ede7da" stroke="#c8bfa8" stroke-width="18"/>
  <circle cx="256" cy="256" r="102" fill="#a88246" stroke="{INK}" stroke-width="10"/>
  <line x1="256" y1="256" x2="196" y2="178" stroke="#ede7da" stroke-width="16" stroke-linecap="round"/>
  <g font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="48" fill="{INK}" text-anchor="middle">
    <text x="116" y="346">0</text><text x="108" y="230">1</text>
    <text x="182" y="132">2</text><text x="312" y="132">3</text>
    <text x="400" y="232">4</text><text x="394" y="346">5</text>
  </g>
</svg>
'''

def make_clock_svg(hour_deg: float, min_deg: float) -> str:
    ticks = []
    for i in range(60):
        ang = math.radians(i * 6 - 90)
        is_h = (i % 5 == 0)
        r_out = 374
        r_in = 320 if is_h else 350
        w = 13 if is_h else 5
        x1, y1 = 512 + math.cos(ang) * r_in, 512 + math.sin(ang) * r_in
        x2, y2 = 512 + math.cos(ang) * r_out, 512 + math.sin(ang) * r_out
        ticks.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{INK}" stroke-width="{w}" stroke-linecap="round"/>')
    ha = math.radians(hour_deg - 90)
    ma = math.radians(min_deg - 90)
    hx, hy = 512 + math.cos(ha) * 210, 512 + math.sin(ha) * 210
    mx, my = 512 + math.cos(ma) * 305, 512 + math.sin(ma) * 305
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <circle cx="512" cy="512" r="466" fill="#6b3e24" stroke="{INK}" stroke-width="16"/>
  <circle cx="512" cy="512" r="394" fill="#f3ede0" stroke="{INK}" stroke-width="10"/>
  {"".join(ticks)}
  <g font-family="DejaVu Serif, Georgia, serif" font-weight="bold" font-size="88" fill="{INK}" text-anchor="middle" dominant-baseline="central">
    <text x="512" y="246">12</text><text x="774" y="514">3</text>
    <text x="512" y="778">6</text><text x="252" y="514">9</text>
  </g>
  <line x1="512" y1="512" x2="{mx:.1f}" y2="{my:.1f}" stroke="{INK}" stroke-width="18" stroke-linecap="round"/>
  <line x1="512" y1="512" x2="{hx:.1f}" y2="{hy:.1f}" stroke="{INK}" stroke-width="26" stroke-linecap="round"/>
  <circle cx="512" cy="512" r="24" fill="{INK}"/>
</svg>
'''

SVGS["wall_clock.svg"] = make_clock_svg(180.0, 0.0)       # 6:00 (Evening)
SVGS["wall_clock_day.svg"] = make_clock_svg(128.0, 118.0) # ~4:20 (Sunny flashback)

# ==============================================================================
# 5. PHONE SCREENS & CHUNKY CURVED BLACK HAND CRADLE (exact sec_01 / sec_06 match!)
# ==============================================================================
SVGS["phone_screen_calling.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1920">
  <rect width="1080" height="1920" fill="#161b26"/>
  <!-- Top signal & battery -->
  <g fill="#dce3ef">
    <rect x="78" y="88" width="14" height="20" rx="3"/><rect x="100" y="78" width="14" height="30" rx="3"/>
    <rect x="122" y="66" width="14" height="42" rx="3"/><rect x="144" y="54" width="14" height="54" rx="3"/>
    <rect x="900" y="58" width="90" height="44" rx="8" fill="none" stroke="#dce3ef" stroke-width="6"/>
    <rect x="910" y="68" width="60" height="24" rx="4" fill="#dce3ef"/>
  </g>
  <text x="540" y="290" font-family="DejaVu Sans, sans-serif" font-size="74" fill="#d8dfea" text-anchor="middle">Calling...</text>
  <text x="540" y="510" font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="210" fill="#ffffff" text-anchor="middle">MY</text>
  <text x="540" y="720" font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="210" fill="#ffffff" text-anchor="middle">WIFE</text>

  <!-- White Ring for Circular Wife Avatar -->
  <circle cx="540" cy="1120" r="248" fill="#ffffff" stroke="#ffffff" stroke-width="18"/>

  <!-- Red Hang-Up Button -->
  <circle cx="540" cy="1620" r="134" fill="#d93026" stroke="#ffffff" stroke-width="10"/>
  <path d="M 454 1612 C 498 1570, 582 1570, 626 1612 C 638 1624, 636 1644, 620 1650 L 592 1658 C 580 1660, 570 1652, 568 1640 L 564 1622 C 548 1616, 532 1616, 516 1622 L 512 1640 C 510 1652, 500 1660, 488 1658 L 460 1650 C 444 1644, 442 1624, 454 1612 Z"
        fill="#ffffff"/>
</svg>
'''

SVGS["phone_screen_voicemail.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1920">
  <!-- Thick Bright Yellow-Gold Case Border + Thick Black Ink Outer Outline (exact sec_06!) -->
  <rect x="14" y="14" width="1052" height="1892" rx="92" fill="#f2c438" stroke="{INK}" stroke-width="28"/>
  <!-- Inner Dark Navy Screen -->
  <rect x="86" y="88" width="908" height="1744" rx="44" fill="#131c2e" stroke="{INK}" stroke-width="14"/>

  <!-- Signal & Battery -->
  <g fill="#dce3ef">
    <rect x="136" y="164" width="14" height="18" rx="2"/><rect x="158" y="154" width="14" height="28" rx="2"/>
    <rect x="180" y="144" width="14" height="38" rx="2"/><rect x="202" y="134" width="14" height="48" rx="2"/>
    <rect x="854" y="138" width="84" height="40" rx="6" fill="none" stroke="#dce3ef" stroke-width="6"/>
    <rect x="864" y="148" width="54" height="20" rx="2" fill="#dce3ef"/>
  </g>

  <!-- Huge Stacked Bold White VOICEMAIL GREETING -->
  <text x="540" y="388" font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="136" fill="#ffffff" text-anchor="middle">VOICEMAIL</text>
  <text x="540" y="544" font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="136" fill="#ffffff" text-anchor="middle">GREETING</text>

  <!-- Big Red Circle Button with Crisp White Outer Ring -->
  <circle cx="540" cy="1536" r="144" fill="none" stroke="#ffffff" stroke-width="18"/>
  <circle cx="540" cy="1536" r="118" fill="#de3528" stroke="{INK}" stroke-width="10"/>
</svg>
'''

# Chunky Curved Black Stickman Arm + Big Round Black Hand Cradling Phone Bottom (exact sec_06!)
SVGS["hand_phone_cradle.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 1024">
  <!-- Thick curving dark-ink stickman arm sweeping in from far left off-screen and cradling phone bottom -->
  <path d="M -80 180 C 160 470, 440 650, 772 648"
        fill="none" stroke="{INK}" stroke-width="136" stroke-linecap="round"/>
  <!-- Big Round Solid Black Hand Under Phone Bottom -->
  <circle cx="808" cy="672" r="162" fill="{INK}"/>
</svg>
'''

# ==============================================================================
# 6. WALLPAPER SPRIGS, RAINDROP WINDOW GLASS, BEADBOARD WAINSCOTING, WOOD PLANKS
# ==============================================================================
sprigs = []
for row in range(4):
    for col in range(4):
        sx = col * 128 + (64 if row % 2 == 1 else 0) + 32
        sy = row * 128 + 64
        sprigs.append(f'''
  <g transform="translate({sx},{sy})" opacity="0.62">
    <path d="M 0 22 C 2 6, -2 -10, 0 -22" fill="none" stroke="#8f8b80" stroke-width="3.2" stroke-linecap="round"/>
    <ellipse cx="-8" cy="4" rx="8" ry="4" transform="rotate(35 -8 4)" fill="#969386"/>
    <ellipse cx="8" cy="-2" rx="8" ry="4" transform="rotate(-35 8 -2)" fill="#969386"/>
    <ellipse cx="-7" cy="-12" rx="7" ry="3.5" transform="rotate(30 -7 -12)" fill="#969386"/>
    <circle cx="0" cy="-24" r="4" fill="#c2958e"/>
  </g>''')

SVGS["wallpaper_pattern.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <rect width="512" height="512" fill="#ddd5c7"/>
  {"".join(sprigs)}
</svg>
'''

# Raindrop trails & sparkling beads on window glass (exact sec_01 / sec_03 / sec_05!)
drops = []
for i in range(14):
    tx = 36 + i * 70 + ((i * 19) % 23)
    ty0 = (i * 83) % 240
    ty1 = min(1000, ty0 + 420 + (i * 97) % 360)
    wiggle = 12 if i % 2 == 0 else -12
    drops.append(
        f'<path d="M {tx} {ty0} C {tx+wiggle} {(ty0+ty1)*0.33:.0f}, {tx-wiggle} {(ty0+ty1)*0.66:.0f}, {tx+wiggle*0.5:.0f} {ty1}" '
        f'fill="none" stroke="#d8e6f5" stroke-width="5" stroke-linecap="round" opacity="0.52"/>'
    )
    drops.append(f'<circle cx="{tx+wiggle*0.5:.0f}" cy="{ty1}" r="11" fill="#e6f0fa" stroke="#36465c" stroke-width="3" opacity="0.78"/>')
for i in range(140):
    rx = (i * 73 + 29) % 980 + 20
    ry = (i * 137 + 41) % 980 + 20
    rr = 4 + (i % 7) * 1.4
    drops.append(f'<circle cx="{rx}" cy="{ry}" r="{rr:.1f}" fill="#e8f2fc" stroke="#2f3f54" stroke-width="2" opacity="0.70"/>')
    drops.append(f'<circle cx="{rx - rr*0.3:.1f}" cy="{ry - rr*0.3:.1f}" r="{rr*0.32:.1f}" fill="#ffffff" opacity="0.85"/>')

SVGS["window_rain.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#8ca3bf" opacity="0.10"/>
  {"".join(drops)}
</svg>
'''

# Vertical Beadboard Slate-Blue Wainscoting Planks
bead_lines = []
for x in range(0, 512, 32):
    bead_lines.append(f'<rect x="{x}" y="0" width="32" height="512" fill="{"#62809c" if (x//32)%2==0 else "#5c7994"}"/>')
    bead_lines.append(f'<line x1="{x}" y1="0" x2="{x}" y2="512" stroke="#3c5269" stroke-width="3.5" opacity="0.75"/>')
    bead_lines.append(f'<line x1="{x+3}" y1="0" x2="{x+3}" y2="512" stroke="#7d9cb8" stroke-width="1.8" opacity="0.45"/>')

SVGS["wainscot_planks.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  {"".join(bead_lines)}
</svg>
'''

# Warm Honey-Oak Floor Planks
plank_paths = []
plank_colors = ["#b37f4c", "#a87443", "#bc8753", "#ae7a48", "#b7824f", "#a4703f", "#b5804d", "#ac7846"]
for idx in range(8):
    y0 = idx * 128
    col = plank_colors[idx]
    plank_paths.append(f'<rect x="0" y="{y0}" width="1024" height="128" fill="{col}"/>')
    for g in range(5):
        gy = y0 + 18 + g * 24
        amp = 5 + (g % 3) * 3.5
        plank_paths.append(
            f'<path d="M 0 {gy} C 256 {gy - amp}, 512 {gy + amp}, 768 {gy - amp * 0.6:.1f} C 896 {gy + amp * 0.5:.1f}, 960 {gy}, 1024 {gy}" '
            f'fill="none" stroke="#6e4826" stroke-width="{3 + (g % 2) * 2}" opacity="0.18"/>'
        )
    plank_paths.append(f'<line x1="0" y1="{y0}" x2="1024" y2="{y0}" stroke="#593a1f" stroke-width="5" opacity="0.62"/>')
    vx = ((idx * 347) + 180) % 900 + 60
    plank_paths.append(f'<line x1="{vx}" y1="{y0}" x2="{vx}" y2="{y0 + 128}" stroke="#593a1f" stroke-width="5" opacity="0.55"/>')

SVGS["wood_planks.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  {"".join(plank_paths)}
</svg>
'''

CHAR_FILES = {
    "oldman_head.svg", "oldman_body.svg", "oldman_hand.svg",
    "eyes_open.svg", "eyes_happy.svg", "eyes_closed.svg", "eyes_surprised.svg",
    "mouth_smile.svg", "mouth_talk_open.svg", "mouth_sad.svg",
    "wife_head.svg", "wife_body.svg",
    "wife_eyes_open.svg", "wife_eyes_happy.svg", "wife_eyes_closed.svg",
    "wife_mouth_smile.svg", "wife_mouth_talk.svg",
    "wife_portrait.svg", "hand_phone_cradle.svg",
}

for filename, content in SVGS.items():
    svg_path = os.path.join(SVG_DIR, filename)
    with open(svg_path, "w", encoding="utf-8") as f:
        f.write(content)

    out_dir = CHAR_DIR if filename in CHAR_FILES else TEX_DIR
    png_name = filename.replace(".svg", ".png")
    png_path = os.path.join(out_dir, png_name)

    if filename in ("phone_screen_calling.svg", "phone_screen_voicemail.svg"):
        w, h = "1080", "1920"
    elif filename == "hand_phone_cradle.svg":
        w, h = "3200", "2048"
    elif filename == "art_fern.svg":
        w, h = "1024", "1280"
    elif filename == "art_hills.svg":
        w, h = "1280", "1024"
    else:
        w, h = "2048", "2048"

    subprocess.run(["rsvg-convert", "-w", w, "-h", h, "-o", png_path, svg_path], check=True)
    print(f"Rendered {filename} -> {os.path.relpath(png_path, ROOT)} ({w}x{h})")
