enum MessageScore { normal, bad, good, none }

MessageScore stringToMessageScore(String? score) {
  const scoreMap = {
    'normal': MessageScore.normal,
    'bad': MessageScore.bad,
    'good': MessageScore.good,
  };

  return score != null
      ? scoreMap[score] ?? MessageScore.none
      : MessageScore.none;
}
