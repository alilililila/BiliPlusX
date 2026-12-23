enum UserInfoType {
  fan('粉丝'),
  follow('关注'),
  like('获赞'),
  ;

  final String title;

  const UserInfoType(this.title);
}