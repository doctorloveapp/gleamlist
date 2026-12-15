typedef OcrBox = ({int left, int top, int right, int bottom});
typedef OcrLine = ({String text, double confidence, OcrBox box});
typedef OcrResult = ({int width, int height, List<OcrLine> lines});

int boxWidth(OcrBox box) => box.right - box.left;
int boxHeight(OcrBox box) => box.bottom - box.top;
double centerY(OcrBox box) => (box.top + box.bottom) / 2;

enum ImportIssueKind { unreadable, noRows, top, middle, bottom }

typedef ImportIssue = ({int screenshot, ImportIssueKind kind});

class ImportPayload {
  const ImportPayload(this.rows, this.issues);
  final List<String> rows;
  final List<ImportIssue> issues;
}

typedef ImportResult = ({int recognized, int added, bool changed});
