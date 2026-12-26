/// Pictures drawn by Harf itself (lib/widgets/art) for words where no emoji
/// shows the right thing. A pack refers to one as `"picture": "art:<id>"`.
const artPrefix = 'art:';

const artPictureIds = {
  'red-cap', 'log', 'bug-net', 'mud', 'box-tumble', 'pot', 'red-ball', 'dates', 'chair-ball', 'apple-tree', 'yak', //
};

bool isArtPicture(String picture) => picture.startsWith(artPrefix);

String? artIdOf(String picture) => isArtPicture(picture) ? picture.substring(artPrefix.length) : null;
