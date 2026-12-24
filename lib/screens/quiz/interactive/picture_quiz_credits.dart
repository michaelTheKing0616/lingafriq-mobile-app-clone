import 'package:flutter/foundation.dart';

/// Image credits for the picture-quiz photos (assets/images/picture_quiz/).
/// Registered with [LicenseRegistry] at startup, so they appear on the
/// standard Flutter licences page. Sources: license-free picks, 24 Dec 2026.
/// CC0 and Kaboompics photos need no attribution and are not listed.
const List<PictureQuizCredit> kPictureQuizCredits = [
  PictureQuizCredit('banana', 'Banana isolated on white', 'robin_24',
      'CC BY 2.0', 'https://creativecommons.org/licenses/by/2.0/',
      'https://commons.wikimedia.org/wiki/File:Banana_isolated_on_white.jpg'),
  PictureQuizCredit('book', 'Book', 'Horia Varlan', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/10361931@N06/4268897748'),
  PictureQuizCredit('car', 'Car', 'carolinqua', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/23706327@N03/2258477735'),
  PictureQuizCredit('chicken', 'Chicken', 'MonkeyMyshkin', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/27462949@N00/3654079063'),
  PictureQuizCredit('child', 'Child', 'Nithi clicks', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/47850033@N08/24446260174'),
  // The photographer's name is only on the Flickr page.
  PictureQuizCredit('clothing', 'Clothing', 'see Flickr page', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/85546319@N04/13949807216'),
  PictureQuizCredit('corn', 'Corn', 'Muffet', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/53133240@N00/7564086796'),
  PictureQuizCredit('family', 'Family', 'amira_a', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/46646401@N06/14944935853'),
  PictureQuizCredit('food', 'Food', 'sshreeves', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/41984492@N00/5958580405'),
  PictureQuizCredit('money', 'Money', 'Shardayyy', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/13983135@N08/8042100022'),
  PictureQuizCredit('pepper', 'Pepper', 'Sharunas Jurevic', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/51671102@N04/5571468411'),
  PictureQuizCredit('rain', 'Rain', "It's No Game", 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/29057345@N04/4914379424'),
  PictureQuizCredit('school', 'School', 'William Brehm', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/53343676@N02/4940918666'),
  PictureQuizCredit('tea', 'Tea', 'see Flickr page', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/158790927@N08/39683422031'),
  PictureQuizCredit('water', 'Water', 'blmurch', 'CC BY 2.0',
      'https://creativecommons.org/licenses/by/2.0/',
      'https://www.flickr.com/photos/82439748@N00/2754681293'),
];

class PictureQuizCredit {
  const PictureQuizCredit(this.key, this.title, this.creator, this.licence,
      this.licenceUrl, this.sourceUrl);

  final String key;
  final String title;
  final String creator;
  final String licence;
  final String licenceUrl;
  final String sourceUrl;
}

/// Adds the picture-quiz photo credits to the app's licences page.
void registerPictureQuizCredits() {
  LicenseRegistry.addLicense(() async* {
    for (final c in kPictureQuizCredits) {
      yield LicenseEntryWithLineBreaks(
        <String>['Picture quiz photo: ${c.key}'],
        '"${c.title}" by ${c.creator}, ${c.licence} (${c.licenceUrl}).\n'
        'Source: ${c.sourceUrl}\nResized for display.',
      );
    }
  });
}
