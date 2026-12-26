import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:flutter/material.dart';

/// Picture of a crop on a round background. Crops without a picture of their
/// own get a seedling rather than one that looks like another crop.
class CropPicture extends StatelessWidget {
  const CropPicture(this.englishName, {super.key, this.size = 44});

  final String englishName;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.19),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: appColorsOf(context).accent.withValues(alpha: 0.13),
        ),
        child: Image.asset('assets/crops/${cropPictureOf(englishName)}.png',
            excludeFromSemantics: true),
      );
}

/// Parts of the names the markets use. The first match counts, so names that
/// contain another one come before it.
const _pictures = {
  'sweet potato': 'sweet_potato',
  'baby corn|sweet corn|maize': 'maize',
  'corriander seed|coriander seed|methi seed|cummin|jeera|ajwan|soanf|pepper|cotton|oil|sugar|jaggery|gur(':
      'plant',
  'custard apple|cashew|oil seed': 'plant',
  'pineapple': 'pineapple',
  'mousambi|orange|kinnow': 'orange',
  'lemon|lime': 'lemon',
  'tomato': 'tomato',
  'brinjal': 'brinjal',
  'onion green|leafy|cabbage|spinach|amarant|amranth|methi(|saag|lettuce':
      'leafy',
  'onion': 'onion',
  'potato': 'potato',
  'capsicum': 'capsicum',
  'chilli|chili|chilly': 'chilli',
  'banana': 'banana',
  'cauliflower|broccoli': 'broccoli',
  'carrot': 'carrot',
  'broken rice|beaten rice|rice': 'rice',
  'paddy|wheat|jowar|bajra|ragi|millet|barley|kutki|samai': 'grain',
  'ginger': 'ginger',
  'garlic': 'garlic',
  'coriander|mint|betal|curry lea': 'herb',
  'coconut|copra': 'coconut',
  'cucum': 'cucumber',
  'mango': 'mango',
  'ground nut|groundnut': 'groundnut',
  'pea wet|peas|pea pod|field pea': 'peas',
  'gram|dal|masur|lentil|arhar|urd|moong|moath|mataki|soyabean|rajma|chana|pulses|cowpea(lobia':
      'beans',
  'water melon': 'watermelon',
  'melon(kakri': 'cucumber',
  'melon': 'melon',
  'apple': 'apple',
  'grape': 'grapes',
  'pear(': 'pear',
  'strawberry': 'strawberry',
  'kiwi': 'kiwi',
  'avocado|buttery': 'avocado',
  'mushroom': 'mushroom',
  'sunflower': 'sunflower',
  'rose(': 'rose',
  'marigold|jasmine|chrysanthemum|tube |lilly|orchid|carnation|flower':
      'flower',
  'fish': 'fish',
  'wood': 'wood',
};

final _parts = [
  for (final MapEntry(:key, :value) in _pictures.entries)
    (key.split('|'), value)
];

String cropPictureOf(String englishName) {
  final name = englishName.toLowerCase();
  for (final (parts, picture) in _parts) {
    if (parts.any(name.contains)) return picture;
  }
  return 'plant';
}
