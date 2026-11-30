sealed class RecordEditorEvent<D> {
  const RecordEditorEvent();
}

final class EditorOpened<D> extends RecordEditorEvent<D> {
  const EditorOpened();
}

final class EditorSaved<D> extends RecordEditorEvent<D> {
  const EditorSaved(this.buildDraft);

  final D Function() buildDraft;
}

final class EditorDeleted<D> extends RecordEditorEvent<D> {
  const EditorDeleted();
}
