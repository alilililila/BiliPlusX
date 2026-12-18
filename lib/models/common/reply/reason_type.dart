/// 无法显示父评论的原因分类
enum ReasonType {
  deleted('已删除'),
  blocked('已屏蔽'),
  ;

  final String desc;
  const ReasonType(this.desc);
}