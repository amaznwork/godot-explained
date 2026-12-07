#!/usr/bin/env python3
"""Generates all high-resolution modular SVG illustrations for the project
and renders them to antialiased transparent PNGs via rsvg-convert.
"""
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

# 1. OLDMAN HEAD (organic cream circle, voluminous grey side hair, rounded ears, cel-shading)
SVGS["oldman_head.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="headClip">
      <path d="M 516 176
               C 708 172, 856 312, 852 504
               C 848 698, 704 844, 510 842
               C 316 840, 174 702, 176 508
               C 178 316, 324 180, 516 176 Z"/>
    </clipPath>
    <clipPath id="hairLClip">
      <path d="M 218 358
               C 148 340, 92 388, 102 454
               C 78 486, 86 556, 134 576
               C 144 620, 194 646, 238 618
               C 256 540, 248 424, 218 358 Z"/>
    </clipPath>
    <clipPath id="hairRClip">
      <path d="M 808 358
               C 878 340, 934 388, 924 454
               C 948 486, 940 556, 892 576
               C 882 620, 832 646, 788 618
               C 770 540, 778 424, 808 358 Z"/>
    </clipPath>
  </defs>

  <!-- Left Ear -->
  <path d="M 192 486 C 138 476, 118 532, 136 582 C 150 618, 190 626, 214 600 Z"
        fill="#fdfbf7" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 176 526 C 158 534, 156 566, 174 578"
        fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round" opacity="0.55"/>

  <!-- Right Ear -->
  <path d="M 832 486 C 886 476, 906 532, 888 582 C 874 618, 834 626, 810 600 Z"
        fill="#fdfbf7" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 848 526 C 866 534, 868 566, 850 578"
        fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round" opacity="0.55"/>

  <!-- Left Grey Side Hair with Volume & Soft Tufts -->
  <path d="M 218 358
           C 148 340, 92 388, 102 454
           C 78 486, 86 556, 134 576
           C 144 620, 194 646, 238 618
           C 256 540, 248 424, 218 358 Z"
        fill="#a3a9b3" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <g clip-path="url(#hairLClip)">
    <path d="M 90 510 C 130 572, 200 600, 260 590 L 260 660 L 80 660 Z" fill="{INK}" opacity="0.14"/>
    <path d="M 122 414 C 154 388, 190 388, 212 408" fill="none" stroke="#dce0e6" stroke-width="14" stroke-linecap="round" opacity="0.65"/>
  </g>
  <path d="M 134 468 C 158 456, 184 466, 198 486" fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>

  <!-- Right Grey Side Hair with Volume & Soft Tufts -->
  <path d="M 808 358
           C 878 340, 934 388, 924 454
           C 948 486, 940 556, 892 576
           C 882 620, 832 646, 788 618
           C 770 540, 778 424, 808 358 Z"
        fill="#a3a9b3" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <g clip-path="url(#hairRClip)">
    <path d="M 760 520 C 810 576, 880 594, 940 572 L 940 660 L 760 660 Z" fill="{INK}" opacity="0.14"/>
    <path d="M 898 412 C 868 388, 832 388, 810 408" fill="none" stroke="#dce0e6" stroke-width="14" stroke-linecap="round" opacity="0.65"/>
  </g>
  <path d="M 890 468 C 866 456, 840 466, 826 486" fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>

  <!-- Main Organic Cream Head -->
  <path d="M 516 176
           C 708 172, 856 312, 852 504
           C 848 698, 704 844, 510 842
           C 316 840, 174 702, 176 508
           C 178 316, 324 180, 516 176 Z"
        fill="#fdfbf7"/>

  <!-- Subtle Inner Cel-Shading (12% opacity) & Warm Top Highlight -->
  <g clip-path="url(#headClip)">
    <path d="M 796 248
             C 828 456, 762 722, 520 792
             C 374 834, 240 784, 180 718
             L 240 890 L 890 890 L 890 230 Z"
          fill="{INK}" opacity="0.12"/>
    <path d="M 278 278 C 350 218, 460 198, 558 214"
          fill="none" stroke="#ffffff" stroke-width="26" stroke-linecap="round" opacity="0.72"/>
  </g>

  <!-- Crisp Hand-Inked Head Outline -->
  <path d="M 516 176
           C 708 172, 856 312, 852 504
           C 848 698, 704 844, 510 842
           C 316 840, 174 702, 176 508
           C 178 316, 324 180, 516 176 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# 2. OLDMAN BODY (organic tapered oval torso, textured wool vest, white shirt, brown suspenders w/ gold buckles, voluminous red bow tie)
SVGS["oldman_body.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <pattern id="woolWeave" width="24" height="24" patternUnits="userSpaceOnUse">
      <rect width="24" height="24" fill="#737a84"/>
      <path d="M 0 12 L 24 12 M 12 0 L 12 24" stroke="#626973" stroke-width="2.5" opacity="0.45"/>
      <path d="M 0 0 L 24 24 M 24 0 L 0 24" stroke="#89909a" stroke-width="1.5" opacity="0.28"/>
    </pattern>
    <clipPath id="torsoClip">
      <path d="M 332 162
               C 420 132, 616 132, 704 166
               C 776 196, 806 392, 796 672
               C 788 836, 720 894, 514 894
               C 308 894, 240 834, 232 672
               C 222 396, 256 192, 332 162 Z"/>
    </clipPath>
    <clipPath id="bowtieClip">
      <path d="M 516 218
               C 452 170, 380 156, 366 196
               C 356 226, 360 264, 376 286
               C 394 308, 464 282, 516 250
               C 568 282, 638 308, 656 286
               C 672 264, 676 226, 666 196
               C 652 156, 580 170, 516 218 Z"/>
    </clipPath>
  </defs>

  <!-- Organic Tapered Torso Base (White Shirt) -->
  <path d="M 332 162
           C 420 132, 616 132, 704 166
           C 776 196, 806 392, 796 672
           C 788 836, 720 894, 514 894
           C 308 894, 240 834, 232 672
           C 222 396, 256 192, 332 162 Z"
        fill="#faf7f2"/>

  <g clip-path="url(#torsoClip)">
    <!-- Textured Grey Wool Vest with Curved V-Neck -->
    <path d="M 210 150
             L 398 150
             C 432 288, 474 374, 514 432
             C 554 374, 596 288, 630 150
             L 830 150 L 830 920 L 210 920 Z"
          fill="url(#woolWeave)"/>

    <!-- Vest V-Neck Outline & Center Placket -->
    <path d="M 398 150 C 432 288, 474 374, 514 432 C 554 374, 596 288, 630 150"
          fill="none" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M 514 432 C 516 588, 516 742, 514 900"
          fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>

    <!-- Vest Buttons -->
    <circle cx="514" cy="518" r="15" fill="#2d292d" stroke="{INK}" stroke-width="6"/>
    <circle cx="514" cy="642" r="15" fill="#2d292d" stroke="{INK}" stroke-width="6"/>
    <circle cx="514" cy="766" r="15" fill="#2d292d" stroke="{INK}" stroke-width="6"/>

    <!-- Subtle Wool Pockets -->
    <path d="M 294 694 C 338 700, 390 700, 434 692" fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round" opacity="0.65"/>
    <path d="M 594 692 C 638 700, 690 700, 734 694" fill="none" stroke="{INK}" stroke-width="10" stroke-linecap="round" opacity="0.65"/>

    <!-- Brown Leather Suspenders Following Body Curve -->
    <path d="M 342 152 C 324 388, 316 640, 326 894"
          fill="none" stroke="{INK}" stroke-width="58" stroke-linecap="round"/>
    <path d="M 342 152 C 324 388, 316 640, 326 894"
          fill="none" stroke="#6d4732" stroke-width="34" stroke-linecap="round"/>

    <path d="M 686 152 C 704 388, 712 640, 702 894"
          fill="none" stroke="{INK}" stroke-width="58" stroke-linecap="round"/>
    <path d="M 686 152 C 704 388, 712 640, 702 894"
          fill="none" stroke="#6d4732" stroke-width="34" stroke-linecap="round"/>

    <!-- Gold Suspender Buckles -->
    <rect x="292" y="758" width="66" height="46" rx="10" fill="#e6b84c" stroke="{INK}" stroke-width="11"/>
    <line x1="306" y1="774" x2="344" y2="774" stroke="#fff3c4" stroke-width="6" stroke-linecap="round"/>

    <rect x="670" y="758" width="66" height="46" rx="10" fill="#e6b84c" stroke="{INK}" stroke-width="11"/>
    <line x1="684" y1="774" x2="722" y2="774" stroke="#fff3c4" stroke-width="6" stroke-linecap="round"/>

    <!-- Cel-Shading on Right/Bottom Edge of Torso (12% opacity) -->
    <path d="M 734 156 C 748 450, 728 748, 520 842 C 380 886, 268 854, 224 812 L 220 920 L 820 920 L 820 150 Z"
          fill="{INK}" opacity="0.12"/>
  </g>

  <!-- Main Organic Torso Ink Outline -->
  <path d="M 332 162
           C 420 132, 616 132, 704 166
           C 776 196, 806 392, 796 672
           C 788 836, 720 894, 514 894
           C 308 894, 240 834, 232 672
           C 222 396, 256 192, 332 162 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- White Shirt Collar Flaps -->
  <path d="M 412 146 C 440 198, 474 224, 514 230 C 482 268, 434 282, 404 252 C 392 222, 398 176, 412 146 Z"
        fill="#fdfbf7" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 616 146 C 588 198, 554 224, 514 230 C 546 268, 594 282, 624 252 C 636 222, 630 176, 616 146 Z"
        fill="#fdfbf7" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Voluminous Red Bow Tie with Folds & Cel-Shading -->
  <path d="M 516 218
           C 452 170, 380 156, 366 196
           C 356 226, 360 264, 376 286
           C 394 308, 464 282, 516 250
           C 568 282, 638 308, 656 286
           C 672 264, 676 226, 666 196
           C 652 156, 580 170, 516 218 Z"
        fill="#cc2f2f"/>
  <g clip-path="url(#bowtieClip)">
    <path d="M 350 248 C 446 276, 586 276, 680 244 L 680 320 L 350 320 Z" fill="{INK}" opacity="0.16"/>
    <path d="M 410 226 C 444 234, 474 236, 494 234" fill="none" stroke="{INK}" stroke-width="9" stroke-linecap="round" opacity="0.55"/>
    <path d="M 622 226 C 588 234, 558 236, 538 234" fill="none" stroke="{INK}" stroke-width="9" stroke-linecap="round" opacity="0.55"/>
  </g>
  <path d="M 516 218
           C 452 170, 380 156, 366 196
           C 356 226, 360 264, 376 286
           C 394 308, 464 282, 516 250
           C 568 282, 638 308, 656 286
           C 672 264, 676 226, 666 196
           C 652 156, 580 170, 516 218 Z"
        fill="none" stroke="{INK}" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>
  <!-- Bow Tie Center Knot -->
  <path d="M 488 206 C 504 196, 528 196, 544 206 C 552 226, 552 248, 542 264 C 526 274, 506 274, 490 264 C 480 248, 480 226, 488 206 Z"
        fill="#d93838" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# Shared cheek gradient snippet for all eyes layers
CHEEK_DEFS = '''
  <defs>
    <radialGradient id="cheekGrad" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#f28585" stop-opacity="0.52"/>
      <stop offset="62%" stop-color="#f28585" stop-opacity="0.22"/>
      <stop offset="100%" stop-color="#f28585" stop-opacity="0"/>
    </radialGradient>
  </defs>
  <!-- Diffused Rosy Cheeks -->
  <ellipse cx="352" cy="574" rx="74" ry="50" fill="url(#cheekGrad)"/>
  <ellipse cx="708" cy="574" rx="74" ry="50" fill="url(#cheekGrad)"/>
'''

# 3. EYES OPEN (expressive black eyes with white specular catchlights, diffused rosy cheeks, thick curved white eyebrows)
SVGS["eyes_open.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_DEFS}
  <!-- Left & Right Thick Curved White Eyebrows -->
  <path d="M 332 426 C 368 386, 444 384, 476 410 C 484 426, 474 446, 456 444 C 422 430, 372 432, 344 452 C 326 454, 322 438, 332 426 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 728 426 C 692 386, 616 384, 584 410 C 576 426, 586 446, 604 444 C 638 430, 688 432, 716 452 C 734 454, 738 438, 728 426 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Left Expressive Eye + Specular Highlights -->
  <path d="M 418 468 C 446 468, 464 494, 462 526 C 460 558, 442 582, 416 580 C 388 578, 372 554, 374 522 C 376 490, 392 468, 418 468 Z"
        fill="{INK}"/>
  <circle cx="404" cy="502" r="14" fill="#ffffff"/>
  <circle cx="430" cy="542" r="6" fill="#ffffff" opacity="0.85"/>

  <!-- Right Expressive Eye + Specular Highlights -->
  <path d="M 642 468 C 670 468, 688 494, 686 526 C 684 558, 666 582, 640 580 C 612 578, 596 554, 598 522 C 600 490, 616 468, 642 468 Z"
        fill="{INK}"/>
  <circle cx="628" cy="502" r="14" fill="#ffffff"/>
  <circle cx="654" cy="542" r="6" fill="#ffffff" opacity="0.85"/>
</svg>
'''

# 4. EYES HAPPY (warm curved smiling arcs, slightly lifted eyebrows, rosy cheeks)
SVGS["eyes_happy.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_DEFS}
  <!-- Gently Raised Warm White Eyebrows -->
  <path d="M 332 414 C 370 370, 446 368, 478 398 C 486 414, 476 434, 458 432 C 424 416, 374 418, 344 438 C 326 440, 322 426, 332 414 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 728 414 C 690 370, 614 368, 582 398 C 574 414, 584 434, 602 432 C 636 416, 686 418, 716 438 C 734 440, 738 426, 728 414 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Joyful Curved Happy Eyes -->
  <path d="M 366 534 C 386 486, 448 486, 468 534"
        fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 592 534 C 612 486, 674 486, 694 534"
        fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# 4b. EYES CLOSED (natural relaxed downward-curved blink eyelids)
SVGS["eyes_closed.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_DEFS}
  <!-- Relaxed Slightly Lowered White Eyebrows -->
  <path d="M 332 436 C 368 400, 444 398, 476 422 C 484 438, 474 456, 456 454 C 422 440, 372 442, 344 462 C 326 464, 322 448, 332 436 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 728 436 C 692 400, 616 398, 584 422 C 576 438, 586 456, 604 454 C 638 440, 688 442, 716 462 C 734 464, 738 448, 728 436 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Closed Blink Eyelids -->
  <path d="M 364 524 C 394 544, 442 544, 472 524"
        fill="none" stroke="{INK}" stroke-width="17" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 588 524 C 618 544, 666 544, 696 524"
        fill="none" stroke="{INK}" stroke-width="17" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# 5. EYES SURPRISED (large wide eyes, high arched eyebrows)
SVGS["eyes_surprised.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
{CHEEK_DEFS}
  <!-- High Arched Surprised Eyebrows -->
  <path d="M 330 388 C 368 334, 446 332, 478 370 C 484 388, 472 406, 454 402 C 422 382, 374 384, 344 412 C 326 414, 320 400, 330 388 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 730 388 C 692 334, 614 332, 582 370 C 576 388, 588 406, 606 402 C 638 382, 686 384, 716 412 C 734 414, 740 400, 730 388 Z"
        fill="#ffffff" stroke="{INK}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Wide Expressive Eyes -->
  <ellipse cx="418" cy="522" rx="54" ry="66" fill="{INK}"/>
  <circle cx="400" cy="494" r="19" fill="#ffffff"/>
  <circle cx="436" cy="544" r="8" fill="#ffffff" opacity="0.85"/>

  <ellipse cx="642" cy="522" rx="54" ry="66" fill="{INK}"/>
  <circle cx="624" cy="494" r="19" fill="#ffffff"/>
  <circle cx="660" cy="544" r="8" fill="#ffffff" opacity="0.85"/>
</svg>
'''

# 6. MOUTH SMILE
SVGS["mouth_smile.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 442 640 C 484 694, 576 694, 618 640"
        fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
  <!-- Gentle cheek-corner dimples -->
  <path d="M 434 632 C 440 644, 446 650, 452 652" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.45"/>
  <path d="M 626 632 C 620 644, 614 650, 608 652" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round" opacity="0.45"/>
</svg>
'''

# 7. MOUTH TALK OPEN (dark interior + clipped pink tongue)
SVGS["mouth_talk_open.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <clipPath id="mouthClip">
      <path d="M 448 634
               C 492 618, 568 618, 612 634
               C 626 676, 594 742, 530 742
               C 466 742, 434 676, 448 634 Z"/>
    </clipPath>
  </defs>
  <path d="M 448 634
           C 492 618, 568 618, 612 634
           C 626 676, 594 742, 530 742
           C 466 742, 434 676, 448 634 Z"
        fill="#3a1720"/>
  <g clip-path="url(#mouthClip)">
    <!-- Soft pink tongue -->
    <path d="M 468 730 C 492 686, 568 686, 592 730 C 570 756, 490 756, 468 730 Z"
          fill="#eb7e8d"/>
    <!-- Subtle upper teeth hint -->
    <path d="M 470 626 C 508 638, 552 638, 590 626 L 590 646 C 552 654, 508 654, 470 646 Z"
          fill="#fdfbf7"/>
  </g>
  <path d="M 448 634
           C 492 618, 568 618, 612 634
           C 626 676, 594 742, 530 742
           C 466 742, 434 676, 448 634 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# 8. MOUTH SAD
SVGS["mouth_sad.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <path d="M 460 682 C 496 644, 564 644, 600 682"
        fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# 9. WIFE PORTRAIT (voluminous curly silver-grey hair, purple blouse, yellow cardigan with buttons, warm smile)
SVGS["wife_portrait.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <radialGradient id="portraitBg" cx="50%" cy="42%" r="62%">
      <stop offset="0%" stop-color="#fff9ec"/>
      <stop offset="65%" stop-color="#f5e6cc"/>
      <stop offset="100%" stop-color="#e7d0ae"/>
    </radialGradient>
    <radialGradient id="wifeCheek" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#f28585" stop-opacity="0.52"/>
      <stop offset="100%" stop-color="#f28585" stop-opacity="0"/>
    </radialGradient>
    <clipPath id="wifeHeadClip">
      <path d="M 512 240 C 646 238, 742 332, 740 462 C 738 594, 642 688, 512 688 C 382 688, 286 594, 284 462 C 282 332, 378 242, 512 240 Z"/>
    </clipPath>
    <clipPath id="cardiganClip">
      <path d="M 160 1024 C 174 824, 232 714, 364 686 L 660 686 C 792 714, 850 824, 864 1024 Z"/>
    </clipPath>
  </defs>

  <!-- Warm Nostalgic Backdrop -->
  <rect width="1024" height="1024" fill="url(#portraitBg)"/>

  <!-- Soft Botanical Corner Accents -->
  <g opacity="0.55">
    <circle cx="152" cy="176" r="24" fill="#e8b832"/>
    <circle cx="184" cy="196" r="22" fill="#e8b832"/>
    <circle cx="150" cy="218" r="22" fill="#e8b832"/>
    <circle cx="124" cy="196" r="22" fill="#e8b832"/>
    <circle cx="154" cy="196" r="14" fill="#fff8e3"/>

    <circle cx="870" cy="210" r="20" fill="#d9827e"/>
    <circle cx="898" cy="228" r="18" fill="#d9827e"/>
    <circle cx="868" cy="248" r="18" fill="#d9827e"/>
    <circle cx="844" cy="228" r="18" fill="#d9827e"/>
    <circle cx="870" cy="228" r="12" fill="#fff8e3"/>
  </g>

  <!-- Back Curly Silver-Grey Hair Volume + Top Bun -->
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
        fill="#c8cdd6" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <!-- Soft hair curl highlights -->
  <path d="M 454 152 C 490 132, 540 134, 570 156" fill="none" stroke="#eef1f6" stroke-width="14" stroke-linecap="round" opacity="0.8"/>
  <path d="M 248 410 C 234 446, 242 486, 266 508" fill="none" stroke="#9aa1ad" stroke-width="10" stroke-linecap="round" opacity="0.65"/>
  <path d="M 776 410 C 790 446, 782 486, 758 508" fill="none" stroke="#9aa1ad" stroke-width="10" stroke-linecap="round" opacity="0.65"/>

  <!-- Yellow Knit Cardigan & Purple Blouse -->
  <path d="M 160 1024 C 174 824, 232 714, 364 686 L 660 686 C 792 714, 850 824, 864 1024 Z"
        fill="#ebb934"/>
  <g clip-path="url(#cardiganClip)">
    <!-- Purple Blouse V-Center -->
    <path d="M 382 682 L 512 968 L 642 682 Z" fill="#7c5aa6" stroke="{INK}" stroke-width="12" stroke-linejoin="round"/>
    <!-- Cardigan Ribbed Trim & Buttons -->
    <path d="M 358 682 L 496 1024" fill="none" stroke="#d49e1c" stroke-width="26"/>
    <path d="M 666 682 L 528 1024" fill="none" stroke="#d49e1c" stroke-width="26"/>
    <circle cx="446" cy="836" r="15" fill="#6b4522" stroke="{INK}" stroke-width="7"/>
    <circle cx="478" cy="924" r="15" fill="#6b4522" stroke="{INK}" stroke-width="7"/>
    <!-- Subtle Cel-Shading on Cardigan -->
    <path d="M 754 700 C 786 820, 800 940, 800 1024 L 880 1024 L 880 700 Z" fill="{INK}" opacity="0.12"/>
  </g>
  <path d="M 160 1024 C 174 824, 232 714, 364 686 L 660 686 C 792 714, 850 824, 864 1024"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Neck -->
  <path d="M 464 646 L 464 720 C 492 738, 532 738, 560 720 L 560 646 Z"
        fill="#fdfbf7" stroke="{INK}" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Pearl Necklace -->
  <g fill="#ffffff" stroke="{INK}" stroke-width="7">
    <circle cx="412" cy="708" r="15"/>
    <circle cx="444" cy="734" r="16"/>
    <circle cx="478" cy="750" r="16"/>
    <circle cx="512" cy="756" r="17"/>
    <circle cx="546" cy="750" r="16"/>
    <circle cx="580" cy="734" r="16"/>
    <circle cx="612" cy="708" r="15"/>
  </g>

  <!-- Wife Organic Cream Head + Cel-Shading -->
  <path d="M 512 240 C 646 238, 742 332, 740 462 C 738 594, 642 688, 512 688 C 382 688, 286 594, 284 462 C 282 332, 378 242, 512 240 Z"
        fill="#fdfbf7"/>
  <g clip-path="url(#wifeHeadClip)">
    <path d="M 690 278 C 722 440, 672 604, 518 656 C 414 688, 326 648, 280 598 L 320 720 L 760 720 L 760 270 Z"
          fill="{INK}" opacity="0.12"/>
    <!-- Parted Curly Bangs -->
    <path d="M 276 418 C 318 398, 444 344, 512 268 C 460 228, 344 238, 276 340 Z"
          fill="#c8cdd6" stroke="{INK}" stroke-width="13" stroke-linejoin="round"/>
    <path d="M 748 418 C 706 398, 580 344, 512 268 C 564 228, 680 238, 748 340 Z"
          fill="#c8cdd6" stroke="{INK}" stroke-width="13" stroke-linejoin="round"/>
  </g>
  <path d="M 512 240 C 646 238, 742 332, 740 462 C 738 594, 642 688, 512 688 C 382 688, 286 594, 284 462 C 282 332, 378 242, 512 240 Z"
        fill="none" stroke="{INK}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>

  <!-- Diffused Rosy Cheeks -->
  <ellipse cx="384" cy="516" rx="52" ry="34" fill="url(#wifeCheek)"/>
  <ellipse cx="640" cy="516" rx="52" ry="34" fill="url(#wifeCheek)"/>

  <!-- Warm Happy Curved Eyes & Gentle Eyelashes -->
  <path d="M 382 470 C 402 430, 452 430, 470 470" fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round"/>
  <path d="M 554 470 C 572 430, 622 430, 642 470" fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round"/>

  <!-- Warm Loving Smile -->
  <path d="M 448 548 C 482 596, 542 596, 576 548" fill="none" stroke="{INK}" stroke-width="15" stroke-linecap="round"/>
</svg>
'''

# 10. WALL CLOCK (detailed vintage 6:00 clock with wood rim, cel-shading, ticks, numerals)
ticks_svg = []
import math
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
    <clipPath id="dialClip">
      <circle cx="512" cy="512" r="394"/>
    </clipPath>
  </defs>
  <!-- Outer Warm Wood Rim -->
  <circle cx="512" cy="512" r="466" fill="#7a4c2d" stroke="{INK}" stroke-width="16"/>
  <circle cx="512" cy="512" r="434" fill="none" stroke="#9c6741" stroke-width="14" opacity="0.55"/>

  <!-- Cream Clock Dial + Inner Cel-Shadow -->
  <circle cx="512" cy="512" r="394" fill="#fbf6ea"/>
  <g clip-path="url(#dialClip)">
    <path d="M 118 512 A 394 394 0 0 1 906 512 A 394 340 0 0 0 118 512 Z" fill="{INK}" opacity="0.10"/>
  </g>
  <circle cx="512" cy="512" r="394" fill="none" stroke="{INK}" stroke-width="12"/>

  <!-- Minute & Hour Ticks -->
  {"".join(ticks_svg)}

  <!-- Numerals 12, 3, 6, 9 -->
  <g font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="78" fill="{INK}" text-anchor="middle" dominant-baseline="central">
    <text x="512" y="256">12</text>
    <text x="768" y="514">3</text>
    <text x="512" y="772">6</text>
    <text x="256" y="514">9</text>
  </g>

  <!-- Minute Hand (12) -->
  <path d="M 502 544 L 506 232 C 508 218, 516 218, 518 232 L 522 544 Z" fill="{INK}"/>
  <!-- Hour Hand (6:00) -->
  <path d="M 498 480 L 502 706 C 506 720, 518 720, 522 706 L 526 480 Z" fill="{INK}"/>
  <!-- Subtle Brass Center Pin -->
  <circle cx="512" cy="512" r="24" fill="#d9a841" stroke="{INK}" stroke-width="10"/>
</svg>
'''

# 11. PHONE SCREEN CALLING (1080x1920 modern dark call UI with yellow audio waves & red hang-up button)
SVGS["phone_screen_calling.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 1920">
  <defs>
    <radialGradient id="phoneGlow" cx="50%" cy="40%" r="55%">
      <stop offset="0%" stop-color="#3c3220" stop-opacity="0.72"/>
      <stop offset="60%" stop-color="#191e2b" stop-opacity="0.95"/>
      <stop offset="100%" stop-color="#11141d" stop-opacity="1"/>
    </radialGradient>
    <linearGradient id="redBtnGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#f24949"/>
      <stop offset="100%" stop-color="#c92424"/>
    </linearGradient>
  </defs>

  <rect width="1080" height="1920" fill="url(#phoneGlow)"/>

  <!-- Status Bar -->
  <text x="68" y="88" font-family="DejaVu Sans, sans-serif" font-weight="bold" font-size="48" fill="#eef1f7">6:00</text>
  <!-- Signal & Battery -->
  <g fill="#eef1f7">
    <rect x="812" y="72" width="12" height="18" rx="3"/>
    <rect x="832" y="62" width="12" height="28" rx="3"/>
    <rect x="852" y="52" width="12" height="38" rx="3"/>
    <rect x="872" y="42" width="12" height="48" rx="3"/>
    <rect x="912" y="48" width="84" height="40" rx="8" fill="none" stroke="#eef1f7" stroke-width="5"/>
    <rect x="920" y="56" width="58" height="24" rx="4" fill="#6ee07e"/>
    <rect x="1000" y="60" width="8" height="16" rx="2"/>
  </g>

  <!-- Subtle Concentric Golden Audio Halo Rings -->
  <circle cx="540" cy="790" r="286" fill="none" stroke="#f7cb3b" stroke-width="7" opacity="0.55"/>
  <circle cx="540" cy="790" r="342" fill="none" stroke="#f7cb3b" stroke-width="5" opacity="0.30"/>
  <circle cx="540" cy="790" r="398" fill="none" stroke="#f7cb3b" stroke-width="4" opacity="0.14"/>

  <!-- Avatar Ring Frame (Wife portrait composited cleanly inside) -->
  <circle cx="540" cy="790" r="244" fill="#f5e6cc" stroke="#f7cb3b" stroke-width="14"/>

  <!-- Red Hang-Up Button with Cel Highlight -->
  <circle cx="540" cy="1648" r="126" fill="#0d0f15" opacity="0.55"/>
  <circle cx="540" cy="1636" r="126" fill="url(#redBtnGrad)" stroke="{INK}" stroke-width="8"/>
  <path d="M 454 1624 C 498 1582, 582 1582, 626 1624 C 638 1636, 636 1656, 620 1662 L 592 1670 C 580 1672, 570 1664, 568 1652 L 564 1634 C 548 1628, 532 1628, 516 1634 L 512 1652 C 510 1664, 500 1672, 488 1670 L 460 1662 C 444 1656, 442 1636, 454 1624 Z"
        fill="#ffffff"/>
</svg>
'''

# 12. WALLPAPER PATTERN (seamless warm cream floral/geometric vintage wallpaper)
SVGS["wallpaper_pattern.svg"] = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">
  <rect width="512" height="512" fill="#f3e6cf"/>
  <!-- Subtle vertical vintage stripes -->
  <g fill="#ead9bc" opacity="0.72">
    <rect x="0" y="0" width="32" height="512"/>
    <rect x="128" y="0" width="32" height="512"/>
    <rect x="256" y="0" width="32" height="512"/>
    <rect x="384" y="0" width="32" height="512"/>
  </g>
  <!-- Delicate diamond & floral botanical motifs -->
  <g fill="none" stroke="#dcc6a2" stroke-width="4" opacity="0.85">
    <path d="M 80 64 L 104 96 L 80 128 L 56 96 Z"/>
    <path d="M 336 64 L 360 96 L 336 128 L 312 96 Z"/>
    <path d="M 208 192 L 232 224 L 208 256 L 184 224 Z"/>
    <path d="M 464 192 L 488 224 L 464 256 L 440 224 Z"/>
    <path d="M 80 320 L 104 352 L 80 384 L 56 352 Z"/>
    <path d="M 336 320 L 360 352 L 336 384 L 312 352 Z"/>
    <path d="M 208 448 L 232 480 L 208 512 L 184 480 Z"/>
    <path d="M 464 448 L 488 480 L 464 512 L 440 480 Z"/>
  </g>
  <g fill="#e2cca8" opacity="0.9">
    <circle cx="80" cy="96" r="8"/><circle cx="336" cy="96" r="8"/>
    <circle cx="208" cy="224" r="8"/><circle cx="464" cy="224" r="8"/>
    <circle cx="80" cy="352" r="8"/><circle cx="336" cy="352" r="8"/>
    <circle cx="208" cy="480" r="8"/><circle cx="464" cy="480" r="8"/>
  </g>
</svg>
'''

# 13. WOOD PLANKS (seamless warm honey-oak wood grain texture generated in SVG)
plank_paths = []
plank_colors = ["#a36d40", "#996439", "#ad7546", "#9f693d", "#a87042", "#966036", "#a66f41", "#9d673b"]
for idx in range(8):
    y0 = idx * 128
    col = plank_colors[idx]
    plank_paths.append(f'<rect x="0" y="{y0}" width="1024" height="128" fill="{col}"/>')
    # Subtle organic wood grain waves
    for g in range(5):
        gy = y0 + 18 + g * 24
        amp = 6 + (g % 3) * 4
        plank_paths.append(
            f'<path d="M 0 {gy} C 256 {gy - amp}, 512 {gy + amp}, 768 {gy - amp * 0.6:.1f} C 896 {gy + amp * 0.5:.1f}, 960 {gy}, 1024 {gy}" '
            f'fill="none" stroke="#6e4322" stroke-width="{3 + (g % 2) * 2}" opacity="0.22"/>'
        )
    # Plank horizontal seam
    plank_paths.append(f'<line x1="0" y1="{y0}" x2="1024" y2="{y0}" stroke="#4e2e16" stroke-width="5" opacity="0.68"/>')
    # Staggered vertical plank joint
    vx = ((idx * 347) + 180) % 900 + 60
    plank_paths.append(f'<line x1="{vx}" y1="{y0}" x2="{vx}" y2="{y0 + 128}" stroke="#4e2e16" stroke-width="5" opacity="0.62"/>')

SVGS["wood_planks.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  {"".join(plank_paths)}
</svg>
'''

SVGS["oldman_hand.svg"] = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256">
  <defs>
    <clipPath id="handClip">
      <path d="M 128 32 C 184 30, 226 72, 224 128 C 222 184, 182 224, 128 224 C 72 224, 30 184, 32 128 C 34 72, 74 34, 128 32 Z"/>
    </clipPath>
  </defs>
  <path d="M 128 32 C 184 30, 226 72, 224 128 C 222 184, 182 224, 128 224 C 72 224, 30 184, 32 128 C 34 72, 74 34, 128 32 Z"
        fill="#fdfbf7"/>
  <g clip-path="url(#handClip)">
    <path d="M 206 58 C 216 126, 188 192, 124 210 C 82 220, 48 206, 28 186 L 56 244 L 244 244 L 244 48 Z"
          fill="{INK}" opacity="0.12"/>
  </g>
  <path d="M 128 32 C 184 30, 226 72, 224 128 C 222 184, 182 224, 128 224 C 72 224, 30 184, 32 128 C 34 72, 74 34, 128 32 Z"
        fill="none" stroke="{INK}" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# Write SVGs and render to crisp 2048x2048 (or 1080x1920 for phone) PNGs
CHAR_FILES = {
    "oldman_head.svg", "oldman_body.svg", "oldman_hand.svg",
    "eyes_open.svg", "eyes_happy.svg", "eyes_closed.svg", "eyes_surprised.svg",
    "mouth_smile.svg", "mouth_talk_open.svg", "mouth_sad.svg",
    "wife_portrait.svg",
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

    subprocess.run(
        ["rsvg-convert", "-w", w, "-h", h, "-o", png_path, svg_path],
        check=True,
    )
    print(f"Rendered {filename} -> {os.path.relpath(png_path, ROOT)} ({w}x{h})")
