enum ReadingStatus {
  planned('Want to read'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);
  final String label;
}
