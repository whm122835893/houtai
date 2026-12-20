-- ============================================================
-- 数字藏品平台 · BuildAdmin 业务扩展 SQL
-- 适用：BuildAdmin v2.x（ThinkPHP8 + Vue3 + Element Plus）
-- 说明：
--   1. 表前缀：本次约定安装 BuildAdmin 时表前缀留空，业务表全部无前缀（裸表名）；
--      若安装时使用了其它前缀，请全局替换本脚本中的 admin_rule 等系统表名。
--   2. 本脚本包含：业务数据表 + 后台菜单/权限规则(admin_rule)。
--   3. 金额字段一律以「分」落库，前端展示与输入均使用「元」。
--   4. 时间字段沿用 BuildAdmin 惯例（bigint Unix 时间戳）。
-- ============================================================

-- ------------------------------------------------------------
-- 一、业务数据表
-- ------------------------------------------------------------

-- 平台会员（C端用户）
CREATE TABLE IF NOT EXISTS `user` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `nickname` varchar(50) NOT NULL DEFAULT '' COMMENT '昵称',
  `username` varchar(50) NOT NULL DEFAULT '' COMMENT '账号',
  `mobile` varchar(20) NOT NULL DEFAULT '' COMMENT '手机号',
  `email` varchar(100) NOT NULL DEFAULT '' COMMENT '邮箱',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像',
  `real_name` varchar(50) NOT NULL DEFAULT '' COMMENT '实名姓名',
  `idcard` varchar(30) NOT NULL DEFAULT '' COMMENT '身份证号',
  `invite_code` varchar(20) NOT NULL DEFAULT '' COMMENT '我的邀请码',
  `inviter_id` int unsigned NOT NULL DEFAULT 0 COMMENT '邀请人ID',
  `balance` bigint NOT NULL DEFAULT 0 COMMENT '钱包余额(分)',
  `frozen` bigint NOT NULL DEFAULT 0 COMMENT '冻结金额(分)',
  `total_income` bigint NOT NULL DEFAULT 0 COMMENT '累计收入(分)',
  `total_expense` bigint NOT NULL DEFAULT 0 COMMENT '累计支出(分)',
  `order_count` int unsigned NOT NULL DEFAULT 0 COMMENT '订单数',
  `hold_count` int unsigned NOT NULL DEFAULT 0 COMMENT '持仓数',
  `tags` varchar(255) NOT NULL DEFAULT '' COMMENT '用户标签(逗号分隔,如vip,内测,达人)',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=禁用,1=启用',
  `last_login_time` bigint NULL DEFAULT NULL COMMENT '最近登录时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '注册时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_mobile` (`mobile`),
  KEY `idx_invite_code` (`invite_code`),
  KEY `idx_inviter_id` (`inviter_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='平台会员表';

-- 钱包流水
CREATE TABLE IF NOT EXISTS `wallet_log` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '会员ID',
  `type` enum('recharge','consume','income','expense','freeze','unfreeze','refund','admin_adjust') NOT NULL DEFAULT 'income' COMMENT '类型:recharge=充值,consume=消费,income=收款,expense=支出,freeze=冻结,unfreeze=解冻,refund=退款,admin_adjust=后台调整',
  `related_no` varchar(50) NOT NULL DEFAULT '' COMMENT '关联单号',
  `amount` bigint NOT NULL DEFAULT 0 COMMENT '变动金额(分,正收入负支出)',
  `before` bigint NOT NULL DEFAULT 0 COMMENT '变动前余额(分)',
  `after` bigint NOT NULL DEFAULT 0 COMMENT '变动后余额(分)',
  `remark` varchar(255) NOT NULL DEFAULT '' COMMENT '备注',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_related_no` (`related_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='钱包流水表';

-- 藏品分类
CREATE TABLE IF NOT EXISTS `category` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '分类名称',
  `weigh` int NOT NULL DEFAULT 0 COMMENT '排序(越大越前)',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=停用,1=启用',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='藏品分类表';

-- 藏品系列（作品合集，比分类更高一层）
CREATE TABLE IF NOT EXISTS `series` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '系列名称',
  `weigh` int NOT NULL DEFAULT 0 COMMENT '排序(越大越前)',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=停用,1=启用',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `deletetime` bigint(16) unsigned NOT NULL DEFAULT 0 COMMENT '软删除时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='藏品系列表';

-- 藏品
CREATE TABLE IF NOT EXISTS `collection` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '藏品名称',
  `category_id` int unsigned NOT NULL DEFAULT 0 COMMENT '分类ID',
  `series_id` int unsigned NOT NULL DEFAULT 0 COMMENT '系列ID',
  `author` varchar(50) NOT NULL DEFAULT '' COMMENT '作者',
  `publisher` varchar(255) NOT NULL DEFAULT '' COMMENT '发行方(发行主体全称)',
  `cover` varchar(255) NOT NULL DEFAULT '' COMMENT '封面图',
  `price` bigint NOT NULL DEFAULT 0 COMMENT '售价(分)',
  `market_price` bigint NOT NULL DEFAULT 0 COMMENT '市场参考价(分)',
  `stock` int unsigned NOT NULL DEFAULT 0 COMMENT '发行量',
  `sold` int unsigned NOT NULL DEFAULT 0 COMMENT '已售数量',
  `destroyed` int unsigned NOT NULL DEFAULT 0 COMMENT '已销毁数量(永久减量)',
  `detail` mediumtext NULL COMMENT '图文详情(富文本)',
  `resale` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '二级市场:0=关闭,1=开启',
  `transfer_enabled` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '转赠开关:0=禁止,1=允许',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=未发售,1=已排期,2=发售中,3=已下架,4=已售罄',
  `sale_time` bigint NULL DEFAULT NULL COMMENT '开售时间',
  `sale_end_time` bigint NULL DEFAULT NULL COMMENT '发售结束时间(NULL=不限，到期自动置为已售罄，C端仍展示仅停止购买)',
  `resale_price_limit` bigint NOT NULL DEFAULT 0 COMMENT '寄售限价(分，开启二级市场必填，挂单价不得超过)',
  `resale_price_min` bigint NOT NULL DEFAULT 0 COMMENT '寄售限价下限(分,0=不限)',
  `pre_sale_time` bigint NULL DEFAULT NULL COMMENT '优先购开始时间(窗口起点,至开售时间截止)',
  `pre_rule_type` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '优先购资格:0=不启用,1=持有指定藏品,2=白名单用户',
  `pre_rule_value` varchar(1000) NOT NULL DEFAULT '' COMMENT '优先购参数(凭证藏品ID或用户ID,逗号分隔)',
  `pre_limit` int unsigned NOT NULL DEFAULT 1 COMMENT '优先购每人限购数量',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_category_id` (`category_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='藏品表';

-- 订单（一级购/市场购）
CREATE TABLE IF NOT EXISTS `order` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `order_no` varchar(50) NOT NULL DEFAULT '' COMMENT '订单号',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '买家会员ID',
  `type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '类型:1=一级购,2=市场购',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID',
  `box_id` int unsigned NOT NULL DEFAULT 0 COMMENT '盲盒ID(盲盒订单专用,普通订单为0)',
  `hold_id` int unsigned NOT NULL DEFAULT 0 COMMENT '关联持仓ID(市场购)',
  `num` int unsigned NOT NULL DEFAULT 1 COMMENT '数量',
  `amount` bigint NOT NULL DEFAULT 0 COMMENT '实付金额(分)',
  `pay_type` varchar(20) NOT NULL DEFAULT '' COMMENT '支付方式:wechat/alipay/balance',
  `pay_no` varchar(64) NOT NULL DEFAULT '' COMMENT '第三方支付单号',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=待支付,1=已支付,2=已取消,3=已退款',
  `paytime` bigint NULL DEFAULT NULL COMMENT '支付时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '下单时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_collection_id` (`collection_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='订单表';

-- NFT 持仓（每一个数字藏品凭证）
CREATE TABLE IF NOT EXISTS `hold` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `sn` varchar(30) NOT NULL DEFAULT '' COMMENT '藏品编号',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '所属藏品ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '持有人ID',
  `source` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '来源:1=一级购,2=市场购,3=定向发放,4=抽奖,5=合成,6=邀请奖励,7=置换',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=持有,1=寄售中,2=已锁定,3=已回收',
  `sell_order_id` int unsigned NOT NULL DEFAULT 0 COMMENT '关联寄售单ID',
  `claim_status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '领取状态:0=待领取,1=已领取(空投领取式到账用)',
  `ref_id` int unsigned NOT NULL DEFAULT 0 COMMENT '来源业务ID(空投任务ID等)',
  `recycle_info` varchar(500) NOT NULL DEFAULT '' COMMENT '回收信息JSON{reason,note,time}',
  `mint_time` bigint NULL DEFAULT NULL COMMENT '铸造时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '获得时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_sn` (`sn`),
  KEY `idx_collection_id` (`collection_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='NFT持仓表';

-- 市场寄售挂单
CREATE TABLE IF NOT EXISTS `market_order` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `order_no` varchar(50) NOT NULL DEFAULT '' COMMENT '挂单号',
  `seller_id` int unsigned NOT NULL DEFAULT 0 COMMENT '卖家会员ID',
  `hold_id` int unsigned NOT NULL DEFAULT 0 COMMENT '持仓ID',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID',
  `price` bigint NOT NULL DEFAULT 0 COMMENT '单价(分)',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=在售,1=已售,2=已下架',
  `buyer_id` int unsigned NOT NULL DEFAULT 0 COMMENT '买家会员ID',
  `soldtime` bigint NULL DEFAULT NULL COMMENT '售出时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '挂单时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  KEY `idx_seller_id` (`seller_id`),
  KEY `idx_collection_id` (`collection_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='市场寄售挂单表';

-- 市场求购单
CREATE TABLE IF NOT EXISTS `market_buy` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '求购人ID',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID',
  `price` bigint NOT NULL DEFAULT 0 COMMENT '求购单价(分)',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=求购中,1=已完成,2=已取消',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_collection_id` (`collection_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='市场求购单表';

-- 定向发放任务
CREATE TABLE IF NOT EXISTS `airdrop_task` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '任务名称',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID',
  `num` int unsigned NOT NULL DEFAULT 0 COMMENT '发放份数',
  `rule_type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '目标规则:1=指定用户,2=全部用户,3=按邀请数,4=持有指定藏品,5=持仓门槛,6=白名单导入,7=按消费金额,8=按注册时间,9=随机抽样,10=按用户标签,11=邀请排行',
  `rule_value` varchar(2000) NOT NULL DEFAULT '' COMMENT '规则参数(按rule_type含义不同)',
  `success_num` int unsigned NOT NULL DEFAULT 0 COMMENT '成功数',
  `fail_num` int unsigned NOT NULL DEFAULT 0 COMMENT '失败数',
  `revoke_num` int unsigned NOT NULL DEFAULT 0 COMMENT '已撤销数',
  `claim_mode` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '到账方式:0=直接到账,1=需用户领取',
  `dup_policy` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '重复拥有策略:1=跳过,2=换发抽奖次数,3=强制叠加',
  `dup_reward` int unsigned NOT NULL DEFAULT 0 COMMENT '重复换发抽奖次数(策略=2)',
  `plan_time` bigint NULL DEFAULT NULL COMMENT '定时空投时间(到点由定时任务执行)',
  `reason` varchar(255) NOT NULL DEFAULT '' COMMENT '空投凭证文案(C端展示发放原因)',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=待发放,1=发放中,2=完成',
  `admin_id` int unsigned NOT NULL DEFAULT 0 COMMENT '创建管理员',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_collection_id` (`collection_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='定向发放任务表';

-- 抽奖活动
CREATE TABLE IF NOT EXISTS `lottery_activity` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(100) NOT NULL DEFAULT '' COMMENT '活动名称',
  `chance_rules` text NULL COMMENT '次数获取配置(JSON): daily_free签到/register注册/hold持有/invite邀请/consume消耗藏品',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=关闭,1=开启',
  `start_time` bigint NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` bigint NULL DEFAULT NULL COMMENT '结束时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='抽奖活动表';

-- 抽奖次数流水
CREATE TABLE IF NOT EXISTS `lottery_chance` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动ID(0=通用)',
  `num` int NOT NULL DEFAULT 0 COMMENT '变动次数(正增负减)',
  `source` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '来源:1=每日签到,2=新人注册,3=持有藏品,4=邀请好友,5=消耗藏品,6=抽奖消耗,7=后台发放',
  `ref` varchar(100) NOT NULL DEFAULT '' COMMENT '关联说明(藏品名/订单号等)',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_activity` (`user_id`,`activity_id`),
  KEY `idx_source` (`source`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='抽奖次数流水表';

-- 抽奖奖池
CREATE TABLE IF NOT EXISTS `lottery_prize` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '奖品名称',
  `type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '类型:1=藏品,2=抽奖次数,3=谢谢参与',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID(类型=藏品)',
  `num` int unsigned NOT NULL DEFAULT 0 COMMENT '抽奖次数(类型=抽奖次数)',
  `probability` int unsigned NOT NULL DEFAULT 0 COMMENT '概率(万分比)',
  `stock` int unsigned NOT NULL DEFAULT 0 COMMENT '库存',
  `sent` int unsigned NOT NULL DEFAULT 0 COMMENT '已发出',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_activity_id` (`activity_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='抽奖奖池表';

-- 抽奖中奖记录
CREATE TABLE IF NOT EXISTS `lottery_record` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `prize_id` int unsigned NOT NULL DEFAULT 0 COMMENT '奖品ID',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_activity_id` (`activity_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='抽奖记录表';

-- 合成活动
CREATE TABLE IF NOT EXISTS `synthesis` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '活动名称',
  `target_collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '目标藏品ID',
  `materials` text NULL COMMENT '材料配置JSON:[{"collection_id":1,"num":2}]',
  `limit_num` int unsigned NOT NULL DEFAULT 0 COMMENT '限合成次数(0=不限)',
  `done_num` int unsigned NOT NULL DEFAULT 0 COMMENT '已完成次数',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=关闭,1=开启',
  `start_time` bigint NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` bigint NULL DEFAULT NULL COMMENT '结束时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_target_collection_id` (`target_collection_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='合成活动表';

-- 合成记录
CREATE TABLE IF NOT EXISTS `synthesis_record` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `synthesis_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:1=成功,2=失败',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_synthesis_id` (`synthesis_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='合成记录表';

-- 邀请奖励规则
CREATE TABLE IF NOT EXISTS `invite_rule` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `invite_num` int unsigned NOT NULL DEFAULT 0 COMMENT '邀请人数门槛',
  `reward_type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '奖励类型:1=藏品,2=抽奖次数,3=优先购资格',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '奖励藏品ID(类型=藏品)',
  `pre_collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '优先购目标藏品ID(类型=优先购资格,未发售可预配置)',
  `reward_num` int unsigned NOT NULL DEFAULT 0 COMMENT '奖励数量(类型=2抽奖次数/3优先购可用次数)',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=停用,1=启用',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='邀请奖励规则表';

-- 邀请记录
CREATE TABLE IF NOT EXISTS `invite_record` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `inviter_id` int unsigned NOT NULL DEFAULT 0 COMMENT '邀请人ID',
  `invitee_id` int unsigned NOT NULL DEFAULT 0 COMMENT '被邀请人ID',
  `rule_id` int(10) NOT NULL DEFAULT 0 COMMENT '达标的规则ID(0=未关联)',
  `reward_status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '奖励状态:0=未达标,1=已发放',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_inviter_id` (`inviter_id`),
  KEY `idx_invitee_id` (`invitee_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='邀请记录表';

-- 公告
CREATE TABLE IF NOT EXISTS `notice` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(200) NOT NULL DEFAULT '' COMMENT '标题',
  `category` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '分类:1=公告,2=活动,3=系统',
  `content` mediumtext NULL COMMENT '内容(富文本)',
  `is_top` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '置顶:0=否,1=是',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=隐藏,1=显示',
  `publish_time` bigint NULL DEFAULT NULL COMMENT '发布时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='公告表';

-- 公告分类
CREATE TABLE IF NOT EXISTS `notice_category` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(50) NOT NULL DEFAULT '' COMMENT '分类名称',
  `weigh` int(10) NOT NULL DEFAULT 50 COMMENT '权重(越大越前)',
  `status` tinyint(3) unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=隐藏,1=显示',
  `createtime` bigint(16) DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint(16) DEFAULT NULL COMMENT '更新时间',
  `deletetime` bigint(16) unsigned NOT NULL DEFAULT 0 COMMENT '删除时间',
  PRIMARY KEY (`id`),
  KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='公告分类表';
INSERT IGNORE INTO `notice_category` (`id`,`title`,`weigh`,`status`,`createtime`,`updatetime`) VALUES
(1,'公告',60,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(2,'活动',50,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(3,'系统',40,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 轮播
CREATE TABLE IF NOT EXISTS `banner` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(100) NOT NULL DEFAULT '' COMMENT '标题',
  `image` varchar(255) NOT NULL DEFAULT '' COMMENT '图片',
  `link` varchar(255) NOT NULL DEFAULT '' COMMENT '跳转链接',
  `weigh` int NOT NULL DEFAULT 0 COMMENT '排序(越大越前)',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=停用,1=启用',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='轮播表';

-- 运营参数（键值对，分组存储；品牌信息也在此表）
CREATE TABLE IF NOT EXISTS `setting` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '参数名',
  `group` varchar(30) NOT NULL DEFAULT 'base' COMMENT '分组:brand=品牌,trade=交易,activity=活动,reward=奖励',
  `title` varchar(100) NOT NULL DEFAULT '' COMMENT '参数标题',
  `value` text NULL COMMENT '参数值',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='运营参数表';

-- 管理员操作日志（业务审计）
CREATE TABLE IF NOT EXISTS `oper_log` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `admin_id` int unsigned NOT NULL DEFAULT 0 COMMENT '操作管理员ID',
  `admin_name` varchar(50) NOT NULL DEFAULT '' COMMENT '操作人',
  `module` varchar(50) NOT NULL DEFAULT '' COMMENT '模块',
  `action` varchar(50) NOT NULL DEFAULT '' COMMENT '动作',
  `target` varchar(100) NOT NULL DEFAULT '' COMMENT '目标(如 藏品#12)',
  `detail` varchar(1000) NOT NULL DEFAULT '' COMMENT '详情',
  `ip` varchar(50) NOT NULL DEFAULT '' COMMENT 'IP',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_admin_id` (`admin_id`),
  KEY `idx_module` (`module`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理员操作日志表';

-- ------------------------------------------------------------
-- 二、后台菜单与权限规则（admin_rule）
-- 说明：ID 从 200 开始，避免与 BuildAdmin 安装数据冲突。
--   type: menu_dir=菜单目录 menu=菜单项 button=页面按钮
--   name: 权限规则名（控制器路径/动作），同时也是前端路由名
--   component: 前端组件路径
--   只读权限 = 仅授权 index/view 类按钮；写权限需授权 add/edit/del 等。
-- ------------------------------------------------------------

-- 顶级目录：概览
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(200,0,'menu_dir','概览','nft','nft','fa fa-home',NULL,'','',0,'none','',100,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(201,200,'menu','数据仪表盘','nft/dashboard','nft/dashboard','fa fa-dashboard','tab','','/src/views/backend/nft/dashboard/index.vue',1,'none','平台核心数据概览',99,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 顶级目录：业务管理
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(210,0,'menu_dir','业务管理','nft/business','nft/business','fa fa-briefcase',NULL,'','',0,'none','',98,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,210,'menu','用户管理','nft/user','nft/user','fa fa-user','tab','','/src/views/backend/nft/user/index.vue',1,'none','',90,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(212,210,'menu','钱包流水','nft/wallet','nft/wallet','fa fa-money','tab','','/src/views/backend/nft/wallet/index.vue',1,'none','',88,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(213,210,'menu','藏品管理','nft/collection','nft/collection','fa fa-gem','tab','','/src/views/backend/nft/collection/index.vue',1,'none','',87,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(214,210,'menu','分类管理','nft/category','nft/category','fa fa-tags','tab','','/src/views/backend/nft/category/index.vue',1,'none','',86,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(388,210,'menu','系列管理','nft/series','nft/series','fa fa-layer-group','tab','','/src/views/backend/nft/series/index.vue',1,'none','',86,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(215,210,'menu','订单管理','nft/order','nft/order','fa fa-file-text-o','tab','','/src/views/backend/nft/order/index.vue',1,'none','',85,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(216,210,'menu','市场寄售','nft/market','nft/market','fa fa-exchange','tab','','/src/views/backend/nft/market/index.vue',1,'none','',84,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(217,210,'menu','持仓查询','nft/hold','nft/hold','fa fa-cubes','tab','','/src/views/backend/nft/hold/index.vue',1,'none','',83,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(218,210,'menu','定向空投','nft/airdrop','nft/airdrop','fa fa-send-o','tab','','/src/views/backend/nft/airdrop/index.vue',1,'none','',82,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 顶级目录：活动运营
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(230,0,'menu_dir','活动运营','nft/activity','nft/activity','fa fa-magic',NULL,'','',0,'none','',97,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(231,230,'menu','抽奖活动','nft/lottery','nft/lottery','fa fa-gift','tab','','/src/views/backend/nft/lottery/index.vue',1,'none','',82,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(232,230,'menu','合成活动','nft/synthesis','nft/synthesis','fa fa-flask','tab','','/src/views/backend/nft/synthesis/index.vue',1,'none','',81,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(233,230,'menu','邀请有礼','nft/invite','nft/invite','fa fa-handshake-o','tab','','/src/views/backend/nft/invite/index.vue',1,'none','',80,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(236,230,'menu','活动中心','nft/activity','nft/activity','fa fa-flag','tab','','/src/views/backend/nft/activity/index.vue',1,'none','',83,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 顶级目录：内容运营
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(240,0,'menu_dir','内容运营','nft/content','nft/content','fa fa-newspaper-o',NULL,'','',0,'none','',96,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(241,240,'menu','公告管理','nft/notice','nft/notice','fa fa-bullhorn','tab','','/src/views/backend/nft/notice/index.vue',1,'none','',71,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(383,240,'menu','公告分类','nft/noticeCategory','nft/noticeCategory','fa fa-tags','tab','','/src/views/backend/nft/noticeCategory/index.vue',1,'none','',72,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(242,240,'menu','轮播管理','nft/banner','nft/banner','fa fa-image','tab','','/src/views/backend/nft/banner/index.vue',1,'none','',73,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 顶级目录：系统
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(250,0,'menu_dir','系统配置','nft/system','nft/system','fa fa-cog',NULL,'','',0,'none','',88,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(251,240,'menu','系统装修','nft/setting','nft/setting','fa fa-sliders','tab','','/src/views/backend/nft/setting/index.vue',1,'none','',75,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(252,250,'menu','数据清理','nft/cleanup','nft/cleanup','fa fa-trash-o','tab','','/src/views/backend/nft/cleanup/index.vue',1,'none','',78,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(253,250,'menu','日志审计','nft/operlog','nft/operlog','fa fa-shield','tab','','/src/views/backend/nft/operlog/index.vue',1,'none','',77,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 四、新增后台菜单与按钮（显式 ID 菜单须在自增按钮 INSERT 之前执行）
-- 注：盲盒/名录/白名单/转赠/置换/第三方渠道/协议 7 个模块已全部移植（控制器+页面+接口），菜单 status=1 启用
-- ------------------------------------------------------------
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(220,210,'menu','盲盒管理','nft/blindbox','nft/blindbox','fa fa-cube','tab','','/src/views/backend/nft/blindbox/index.vue',1,'none','',78,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(221,210,'menu','名单快照','nft/roster','nft/roster','fa fa-list-ul','tab','','/src/views/backend/nft/roster/index.vue',1,'none','',81,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(222,210,'menu','白名单','nft/whitelist','nft/whitelist','fa fa-id-card-o','tab','','/src/views/backend/nft/whitelist/index.vue',1,'none','',80,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(224,210,'menu','转赠管理','nft/transfer','nft/transfer','fa fa-exchange','tab','','/src/views/backend/nft/transfer/index.vue',1,'none','',77,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(225,210,'menu','置换管理','nft/swap','nft/swap','fa fa-random','tab','','/src/views/backend/nft/swap/index.vue',1,'none','',76,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(256,250,'menu','第三方渠道','nft/thirdparty','nft/thirdparty','fa fa-plug','tab','','/src/views/backend/nft/thirdparty/index.vue',1,'none','',80,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(257,240,'menu','协议管理','nft/agreement','nft/agreement','fa fa-file-text','tab','','/src/views/backend/nft/agreement/index.vue',1,'none','',70,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 页面按钮权限（各页面通用 index + 写操作按钮）
INSERT INTO `admin_rule` (`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
-- 用户管理
(211,'button','查看','nft/user/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','添加','nft/user/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','编辑','nft/user/edit','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','删除','nft/user/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','禁用/启用','nft/user/status','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 钱包流水
(212,'button','查看','nft/wallet/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(212,'button','查看流水明细','nft/wallet/logs','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(212,'button','余额调整','nft/wallet/adjust','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 藏品管理
(213,'button','查看','nft/collection/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(213,'button','添加','nft/collection/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(213,'button','编辑','nft/collection/edit','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(213,'button','删除','nft/collection/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(213,'button','开售','nft/collection/sale','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(213,'button','下架','nft/collection/off','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(213,'button','停止发售','nft/collection/soldout','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 分类管理
(214,'button','查看','nft/category/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(214,'button','添加','nft/category/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(214,'button','编辑','nft/category/edit','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(214,'button','删除','nft/category/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 系列管理
(388,'button','查看','nft/series/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(388,'button','添加','nft/series/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(388,'button','编辑','nft/series/edit','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(388,'button','删除','nft/series/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 订单管理
(215,'button','查看','nft/order/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(215,'button','详情','nft/order/detail','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(215,'button','订单导出','nft/order/export','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 市场寄售
(216,'button','查看','nft/market/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(216,'button','下架','nft/market/off','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(216,'button','查看求购单','nft/market/buys','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 持仓查询
(217,'button','查看','nft/hold/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(217,'button','持仓导出','nft/hold/export','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(217,'button','回收藏品','nft/hold/recycle','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 定向发放
(218,'button','查看','nft/airdrop/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(218,'button','创建任务','nft/airdrop/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(218,'button','执行/重试','nft/airdrop/retry','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(218,'button','撤销批次','nft/airdrop/revoke','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(218,'button','删除任务','nft/airdrop/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(218,'button','发放明细','nft/airdrop/items','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(218,'button','按用户回收','nft/airdrop/revoke_items','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 抽奖活动
(231,'button','查看','nft/lottery/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(231,'button','添加/编辑活动','nft/lottery/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(231,'button','删除活动','nft/lottery/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(231,'button','奖池配置','nft/lottery/prizes','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(231,'button','中奖记录','nft/lottery/records','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(231,'button','次数流水','nft/lottery/chances','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(231,'button','手动补发次数','nft/lottery/grant','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 合成活动
(232,'button','查看','nft/synthesis/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(232,'button','添加/编辑活动','nft/synthesis/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(232,'button','删除活动','nft/synthesis/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(232,'button','合成记录','nft/synthesis/records','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 邀请有礼
(233,'button','查看','nft/invite/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(233,'button','规则保存','nft/invite/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(233,'button','删除规则','nft/invite/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(233,'button','邀请记录','nft/invite/records','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 活动中心
(236,'button','查看','nft/activity/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(236,'button','开启/关闭活动','nft/activity/toggle','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 公告管理
(241,'button','查看','nft/notice/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(241,'button','添加','nft/notice/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(241,'button','编辑','nft/notice/edit','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(241,'button','删除','nft/notice/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(383,'button','查看','nft/noticeCategory/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(383,'button','添加/编辑','nft/noticeCategory/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(383,'button','删除','nft/noticeCategory/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(383,'button','显隐','nft/noticeCategory/status','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 轮播管理
(242,'button','查看','nft/banner/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(242,'button','添加','nft/banner/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(242,'button','编辑','nft/banner/edit','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(242,'button','删除','nft/banner/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 运营参数
(251,'button','查看','nft/setting/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(251,'button','保存','nft/setting/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 数据清理
(252,'button','查看','nft/cleanup/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(252,'button','清理','nft/cleanup/clean','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
-- 日志审计
(253,'button','查看','nft/operlog/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ------------------------------------------------------------
-- 三、运营参数初始数据
-- ------------------------------------------------------------
INSERT INTO `setting` (`name`,`group`,`title`,`value`,`createtime`,`updatetime`) VALUES
('site_logo','brand','平台Logo','/static/images/logo.png',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('site_name','brand','平台名称','灵境数藏',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('sell_fee_rate','trade','寄售手续费率(%)','5',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('transfer_fee','trade','转赠手续费(元,0=免费)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('order_auto_cancel','trade','订单自动取消(分钟)','15',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('market_open','trade','二级市场开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('invite_reward_enable','reward','邀请奖励开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ------------------------------------------------------------
-- 四、签到活动 / 注册活动（v2 追加）
-- ------------------------------------------------------------

-- 签到阶梯奖励规则
CREATE TABLE IF NOT EXISTS `checkin_rule` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `day_num` int unsigned NOT NULL DEFAULT 0 COMMENT '连续签到天数',
  `reward_type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '奖励类型:1=抽奖次数,2=藏品,3=优先购资格',
  `reward_num` int unsigned NOT NULL DEFAULT 1 COMMENT '奖励数量(次数/藏品份数/优先购次数)',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '奖励藏品ID(类型=藏品)',
  `pre_collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '优先购目标藏品ID(类型=优先购资格,未发售可预配置)',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_day_num` (`day_num`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='签到阶梯奖励规则表';

-- 签到记录
CREATE TABLE IF NOT EXISTS `checkin_record` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `checkin_date` date NOT NULL COMMENT '签到日期',
  `continuous_days` int unsigned NOT NULL DEFAULT 1 COMMENT '连续签到天数',
  `reward` varchar(200) NOT NULL DEFAULT '' COMMENT '获得奖励快照(如: 1次抽奖+锦鲤剪纸x1)',
  `is_repair` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '是否补签:0=否,1=是',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_date` (`user_id`,`checkin_date`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='签到记录表';

-- 注册奖励发放记录
CREATE TABLE IF NOT EXISTS `register_log` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '新用户ID',
  `reward` varchar(200) NOT NULL DEFAULT '' COMMENT '新人礼包快照(如: 1次抽奖+锦鲤剪纸x1+优先购2次)',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '奖励藏品ID',
  `inviter_id` int unsigned NOT NULL DEFAULT 0 COMMENT '邀请人ID',
  `inviter_reward` varchar(100) NOT NULL DEFAULT '' COMMENT '邀请人奖励快照',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=待发放,1=已发放',
  `createtime` bigint NULL DEFAULT NULL COMMENT '注册时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_inviter_id` (`inviter_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='注册奖励发放记录表';

-- 菜单（挂载在 230 活动运营目录下）
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(234,230,'menu','签到活动','nft/checkin','nft/checkin','fa fa-calendar-check-o','tab','','/src/views/backend/nft/checkin/index.vue',1,'none','',79,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(235,230,'menu','注册活动','nft/register','nft/register','fa fa-user-plus','tab','','/src/views/backend/nft/register/index.vue',1,'none','',78,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

INSERT INTO `admin_rule` (`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(234,'button','查看','nft/checkin/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(234,'button','保存规则','nft/checkin/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(235,'button','查看','nft/register/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(235,'button','保存配置','nft/register/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 签到/注册参数初始数据
INSERT INTO `setting` (`name`,`group`,`title`,`value`,`createtime`,`updatetime`) VALUES
('ck_enabled','checkin','签到活动开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('ck_daily_type','checkin','每日签到奖励类型:1=抽奖次数,2=藏品,3=优先购资格','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('ck_daily_num','checkin','每日签到奖励数量','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('ck_daily_collection_id','checkin','每日签到奖励藏品ID(类型=藏品)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('ck_daily_pre_collection_id','checkin','每日签到优先购目标藏品ID(类型=优先购资格,未发售可预配置)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('ck_repair_limit','checkin','每月补签次数上限','3',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_enabled','register','注册活动开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_chance','register','注册奖励抽奖次数','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_lot_activity_id','register','注册奖励绑定抽奖活动ID(0=通用,绑定场次未开启时次数待生效)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_collection_id','register','注册赠送藏品ID','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_pre_num','register','新人优先购资格次数','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_pre_collection_id','register','优先购资格目标藏品ID(可预配置未发售藏品,藏品开售后优先购期生效)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_inviter_type','register','邀请人奖励类型:1=抽奖次数,2=藏品,3=优先购资格','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_inviter_num','register','邀请人奖励数量','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_inviter_collection_id','register','邀请人奖励藏品ID(类型=藏品)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('rg_inviter_pre_collection_id','register','邀请人优先购目标藏品ID(类型=优先购资格,未发售可预配置)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ------------------------------------------------------------
-- 五、抽签发售（v3 追加）
-- ------------------------------------------------------------

-- 抽签发售活动
CREATE TABLE IF NOT EXISTS `raffle` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID',
  `total` int unsigned NOT NULL DEFAULT 0 COMMENT '发售数量',
  `per_limit` int unsigned NOT NULL DEFAULT 1 COMMENT '中签者每人限购数量',
  `apply_start` bigint NULL DEFAULT NULL COMMENT '报名开始时间',
  `apply_end` bigint NULL DEFAULT NULL COMMENT '报名截止时间',
  `buy_deadline` bigint NULL DEFAULT NULL COMMENT '中签购买截止时间',
  `apply_count` int unsigned NOT NULL DEFAULT 0 COMMENT '报名人数(冗余)',
  `win_count` int unsigned NOT NULL DEFAULT 0 COMMENT '中签人数(冗余)',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=未开始,1=报名中,2=已截止待抽签,3=已抽签,4=已结束',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_collection_id` (`collection_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='抽签发售活动表';

-- 抽签报名/中签记录
CREATE TABLE IF NOT EXISTS `raffle_apply` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `raffle_id` int unsigned NOT NULL DEFAULT 0 COMMENT '抽签活动ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=待抽签,1=已中签,2=未中签',
  `win_num` int unsigned NOT NULL DEFAULT 0 COMMENT '中签可购数量',
  `paid` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '是否已购买:0=未购,1=已购',
  `createtime` bigint NULL DEFAULT NULL COMMENT '报名时间',
  PRIMARY KEY (`id`),
  KEY `idx_raffle_user` (`raffle_id`,`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='抽签报名记录表';

-- 菜单（业务管理组 210 下）
INSERT INTO `admin_rule` (`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(219,210,'menu','抽签发售','nft/raffle','nft/raffle','fa fa-ticket','tab','','/src/views/backend/nft/raffle/index.vue',1,'none','',79,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

INSERT INTO `admin_rule` (`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(219,'button','查看','nft/raffle/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(219,'button','保存活动','nft/raffle/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(219,'button','删除活动','nft/raffle/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(219,'button','执行抽签','nft/raffle/draw','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(219,'button','报名记录','nft/raffle/applys','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ============================================================
-- v4 增量（2026-11-05）：抽签码 / 多场次 / 盲盒 / 空投明细 / 名录 /
-- 白名单 / 库存池流水 / 转赠 / 置换 / 第三方渠道 / 协议 + 模块总开关种子
-- 与任何具体 C 端解耦，对接哪个 C 端均以此库表为准。
-- ============================================================

-- ------------------------------------------------------------
-- 一、存量表扩展（v1~v3 已建表的补列）
-- ------------------------------------------------------------

-- 1) 抽签活动：补齐码配置三组参数（发码模式/码格式/邀请得码/开奖模式，原型已锁定）
ALTER TABLE `raffle`
  ADD COLUMN `base_mode`   tinyint unsigned NOT NULL DEFAULT 1 COMMENT '中奖口径:1=按人中签(一人一签),2=按签中签(多码多签)' AFTER `per_limit`,
  ADD COLUMN `code_fmt`    tinyint unsigned NOT NULL DEFAULT 1 COMMENT '码格式:1=纯数字10位,2=纯字母8位(去易混淆字符),3=前缀+数字' AFTER `base_mode`,
  ADD COLUMN `code_prefix` varchar(8)  NOT NULL DEFAULT ''  COMMENT '码前缀(格式=3时使用,如 ZH)' AFTER `code_fmt`,
  ADD COLUMN `invite_on`   tinyint unsigned NOT NULL DEFAULT 0 COMMENT '邀请得码:0=关,1=开' AFTER `code_prefix`,
  ADD COLUMN `invite_per`  int unsigned NOT NULL DEFAULT 3 COMMENT '每邀请N人得1码' AFTER `invite_on`,
  ADD COLUMN `invite_cap`  int unsigned NOT NULL DEFAULT 5 COMMENT '邀请得码上限' AFTER `invite_per`,
  ADD COLUMN `invite_new`  tinyint unsigned NOT NULL DEFAULT 1 COMMENT '仅有效新用户计入邀请:1=是,0=否' AFTER `invite_cap`,
  ADD COLUMN `draw_mode`   tinyint unsigned NOT NULL DEFAULT 1 COMMENT '开奖模式:1=按码等概率(抽码),2=按签抽券(单人可中多签)' AFTER `invite_new`,
  ADD COLUMN `max_wins`    int unsigned NOT NULL DEFAULT 0 COMMENT '按签模式下单人最多中签数(0=不限)' AFTER `draw_mode`,
  ADD COLUMN `whitelist`   text NULL COMMENT '定向白名单手机号串(逗号分隔,必中占名额)' AFTER `max_wins`;

-- 2) 空投任务：支持盲盒对象 + 领取式计数
ALTER TABLE `airdrop_task`
  ADD COLUMN `target_type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '对象类型:1=藏品,2=盲盒' AFTER `name`,
  ADD COLUMN `blindbox_id` int unsigned NOT NULL DEFAULT 0 COMMENT '盲盒ID(target_type=2)' AFTER `target_type`,
  ADD COLUMN `claim_pending` int unsigned NOT NULL DEFAULT 0 COMMENT '待领取数(claim_mode=1)' AFTER `revoke_num`;

-- 3) 多场次：规则与记录挂场次 ID（0 = 常驻默认场）
ALTER TABLE `invite_rule`   ADD COLUMN `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动场次ID(0=常驻)' AFTER `id`;
ALTER TABLE `checkin_rule`  ADD COLUMN `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动场次ID(0=常驻)' AFTER `id`;
ALTER TABLE `checkin_record` ADD COLUMN `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动场次ID(0=常驻)' AFTER `id`;
ALTER TABLE `invite_record` ADD COLUMN `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动场次ID(0=常驻)' AFTER `id`;
ALTER TABLE `register_log`  ADD COLUMN `activity_id` int unsigned NOT NULL DEFAULT 0 COMMENT '活动场次ID(0=常驻)' AFTER `id`;

-- ------------------------------------------------------------
-- 二、v4 新增表（共 14 张）
-- ------------------------------------------------------------

-- 1) 抽签码
CREATE TABLE IF NOT EXISTS `raffle_code` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `raffle_id` int unsigned NOT NULL DEFAULT 0 COMMENT '抽签活动ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '持码用户ID',
  `source` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '来源:1=报名,2=邀请,3=后台手动发放',
  `invite_from_user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '邀请人ID(source=2)',
  `code` varchar(32) NOT NULL DEFAULT '' COMMENT '码值(数字10位/字母8位/前缀+数字)',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=有效,1=已中签,2=已作废',
  `remark` varchar(100) NOT NULL DEFAULT '' COMMENT '备注(手动发放原因等)',
  `createtime` bigint NULL DEFAULT NULL COMMENT '发码时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_raffle_code` (`raffle_id`,`code`),
  KEY `idx_raffle_user` (`raffle_id`,`user_id`),
  KEY `idx_invite_from` (`invite_from_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='抽签码表';

-- 2) 多场次活动（邀请/签到/注册统一场次）
CREATE TABLE IF NOT EXISTS `act_session` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '类型:1=邀请,2=签到,3=注册',
  `title` varchar(100) NOT NULL DEFAULT '' COMMENT '场次名称',
  `start_time` bigint NOT NULL DEFAULT 0 COMMENT '开始时间(0=立即)',
  `end_time` bigint NOT NULL DEFAULT 0 COMMENT '结束时间(0=常驻)',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '人工开关:0=关闭,1=开启(展示态=开关×时间窗:已关闭/未开始/开启中/已结束)',
  `config` text NULL COMMENT '场次差异化配置JSON(注册类:chance/collection_id/pre_num/inviter等)',
  `admin_id` int unsigned NOT NULL DEFAULT 0 COMMENT '创建管理员',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`),
  KEY `idx_type_status` (`type`,`status`,`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='多场次活动表';

-- 3) 盲盒
CREATE TABLE IF NOT EXISTS `blindbox` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '盲盒名称',
  `cover` varchar(255) NOT NULL DEFAULT '' COMMENT '封面图',
  `description` varchar(500) NOT NULL DEFAULT '' COMMENT '描述',
  `price` bigint NOT NULL DEFAULT 0 COMMENT '售价(分)',
  `total_supply` int unsigned NOT NULL DEFAULT 0 COMMENT '发行总量',
  `sold_count` int unsigned NOT NULL DEFAULT 0 COMMENT '已售数量',
  `airdropped` int unsigned NOT NULL DEFAULT 0 COMMENT '已空投数量(独立账,不吃藏品库存池)',
  `limit_per_user` int unsigned NOT NULL DEFAULT 1 COMMENT '每人限购',
  `rule_text` text NULL COMMENT '玩法规则(富文本)',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=下架,1=上架',
  `admin_id` int unsigned NOT NULL DEFAULT 0 COMMENT '创建管理员',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`),
  KEY `idx_status` (`status`,`is_deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='盲盒表';

-- 4) 盲盒奖池
CREATE TABLE IF NOT EXISTS `blindbox_prize` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `box_id` int unsigned NOT NULL DEFAULT 0 COMMENT '盲盒ID',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID(0=空盒条目,库存降级)',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '奖品名称快照',
  `probability` int unsigned NOT NULL DEFAULT 0 COMMENT '概率(万分比)',
  `quantity` int unsigned NOT NULL DEFAULT 0 COMMENT '份数',
  `sent` int unsigned NOT NULL DEFAULT 0 COMMENT '已开出',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=停用,1=启用',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_box_id` (`box_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='盲盒奖池表';

-- 5) 开盒记录
CREATE TABLE IF NOT EXISTS `blindbox_record` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `box_id` int unsigned NOT NULL DEFAULT 0 COMMENT '盲盒ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `order_id` int unsigned NOT NULL DEFAULT 0 COMMENT '关联订单ID',
  `prize_id` int unsigned NOT NULL DEFAULT 0 COMMENT '奖池条目ID',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '开出藏品ID(0=空盒)',
  `prize_name` varchar(100) NOT NULL DEFAULT '' COMMENT '奖品名称快照(如: 空盒(库存降级))',
  `hold_id` int unsigned NOT NULL DEFAULT 0 COMMENT '开出的持仓ID(空盒=0)',
  `createtime` bigint NULL DEFAULT NULL COMMENT '开盒时间',
  PRIMARY KEY (`id`),
  KEY `idx_box_id` (`box_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='盲盒开盒记录表';

-- 6) 空投明细（逐人逐条，撤销/回收/补发的对账基础）
CREATE TABLE IF NOT EXISTS `airdrop_item` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `task_id` int unsigned NOT NULL DEFAULT 0 COMMENT '空投任务ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `mobile` varchar(20) NOT NULL DEFAULT '' COMMENT '手机号快照',
  `target_type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '对象类型:1=藏品,2=盲盒',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID(target_type=1)',
  `blindbox_id` int unsigned NOT NULL DEFAULT 0 COMMENT '盲盒ID(target_type=2)',
  `num` int unsigned NOT NULL DEFAULT 1 COMMENT '份数',
  `hold_id` int unsigned NOT NULL DEFAULT 0 COMMENT '发放的持仓ID(藏品类)',
  `status` tinyint unsigned NOT NULL DEFAULT 2 COMMENT '状态:0=已撤销,1=已发放,2=发放失败',
  `grant_time` bigint NULL DEFAULT NULL COMMENT '发放时间',
  `revoke_time` bigint NULL DEFAULT NULL COMMENT '撤销时间',
  `remark` varchar(100) NOT NULL DEFAULT '' COMMENT '备注',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  KEY `idx_task_status` (`task_id`,`status`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_collection_status` (`collection_id`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='空投发放明细表';

-- 7) 名单快照
CREATE TABLE IF NOT EXISTS `roster` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '名录名称(如: 10-27 15:00 前签到用户)',
  `cond_type` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '圈选条件:1=签到,2=持有藏品,3=消费,4=注册时间,5=手工导入',
  `cond_value` varchar(1000) NOT NULL DEFAULT '' COMMENT '条件参数JSON(时间窗/藏品ID/金额等)',
  `cond_desc` varchar(200) NOT NULL DEFAULT '' COMMENT '条件描述快照',
  `user_count` int unsigned NOT NULL DEFAULT 0 COMMENT '人数',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=停用,1=启用',
  `admin_id` int unsigned NOT NULL DEFAULT 0 COMMENT '创建管理员',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='发放名录表';

-- 8) 名单快照明细
CREATE TABLE IF NOT EXISTS `roster_item` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `roster_id` int unsigned NOT NULL DEFAULT 0 COMMENT '名录ID',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `mobile` varchar(20) NOT NULL DEFAULT '' COMMENT '手机号快照',
  `reason` varchar(200) NOT NULL DEFAULT '' COMMENT '入选原因(如: 2026-10-27 15:00 前有签到记录)',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_roster_user` (`roster_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='名录明细表';

-- 9) 白名单（优先购资格载体）
CREATE TABLE IF NOT EXISTS `whitelist` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `mobile` varchar(20) NOT NULL DEFAULT '' COMMENT '手机号',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID(匹配后回填)',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '适用藏品ID(0=全部)',
  `max_qty` int unsigned NOT NULL DEFAULT 1 COMMENT '限购数量',
  `expires` bigint NOT NULL DEFAULT 0 COMMENT '过期时间(0=永久)',
  `remark` varchar(100) NOT NULL DEFAULT '' COMMENT '备注(VIP大客户/内部员工/渠道合作)',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=停用,1=启用',
  `admin_id` int unsigned NOT NULL DEFAULT 0 COMMENT '创建管理员',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`),
  KEY `idx_mobile` (`mobile`),
  KEY `idx_collection_id` (`collection_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='白名单表';

-- 10) 转赠
CREATE TABLE IF NOT EXISTS `transfer` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `transfer_no` varchar(50) NOT NULL DEFAULT '' COMMENT '转赠单号',
  `hold_id` int unsigned NOT NULL DEFAULT 0 COMMENT '持仓ID',
  `collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '藏品ID',
  `from_user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '转出用户',
  `to_user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '接收用户',
  `to_mobile` varchar(20) NOT NULL DEFAULT '' COMMENT '接收手机号快照',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=待接收,1=已完成,2=已撤销(后台),3=已取消(发起方)',
  `done_time` bigint NULL DEFAULT NULL COMMENT '完成时间',
  `createtime` bigint NULL DEFAULT NULL COMMENT '发起时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_transfer_no` (`transfer_no`),
  KEY `idx_from_user` (`from_user_id`),
  KEY `idx_to_user` (`to_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='转赠记录表';

-- 11) 置换
CREATE TABLE IF NOT EXISTS `swap` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `swap_no` varchar(50) NOT NULL DEFAULT '' COMMENT '置换单号',
  `user_id` int unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `out_collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '付出藏品ID',
  `out_num` int unsigned NOT NULL DEFAULT 1 COMMENT '付出数量',
  `in_collection_id` int unsigned NOT NULL DEFAULT 0 COMMENT '换入藏品ID',
  `in_num` int unsigned NOT NULL DEFAULT 1 COMMENT '换入数量',
  `status` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '状态:0=待处理,1=已完成,2=已失败',
  `remark` varchar(200) NOT NULL DEFAULT '' COMMENT '备注',
  `createtime` bigint NULL DEFAULT NULL COMMENT '时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_swap_no` (`swap_no`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='置换记录表';

-- 12) 第三方渠道配置 / 协议
CREATE TABLE IF NOT EXISTS `thirdparty` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `channel` varchar(20) NOT NULL DEFAULT 'pay' COMMENT '渠道类别:pay=支付',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '渠道名称(如: 汇付天下钱包/易宝支付)',
  `enabled` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '启用:0=否,1=是(C端按启用渠道展示支付方式)',
  `config` text NULL COMMENT '渠道参数JSON(sys_id/merchant_id/private_key/cert_sn/gateway等)',
  `weigh` int NOT NULL DEFAULT 0 COMMENT '排序(越大越前)',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`),
  KEY `idx_channel` (`channel`,`enabled`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='第三方渠道配置表';

CREATE TABLE IF NOT EXISTS `agreement` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '协议名称(用户服务协议/隐私政策)',
  `version` varchar(20) NOT NULL DEFAULT '' COMMENT '版本号(v2.1)',
  `content` mediumtext NULL COMMENT '内容(富文本)',
  `effective_time` bigint NULL DEFAULT NULL COMMENT '生效时间',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=下线,1=生效',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  `is_deleted` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '软删:0=否,1=是',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='协议版本表';

-- ------------------------------------------------------------
-- 三、运营参数种子（模块总开关 + 主题跟随）
-- ------------------------------------------------------------
INSERT INTO `setting` (`name`,`group`,`title`,`value`,`createtime`,`updatetime`) VALUES
('site_theme','brand','C端主题主色(后台主色跟随)','#4a8ff7',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('admin_theme_mode','brand','后台配色模式(sync_c=同步C端/custom=自主配色)','sync_c',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('admin_theme_color','brand','后台页面主色(自主配色模式)','#4a8ff7',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('admin_sidebar_color','brand','后台侧边栏色(空=跟随页面主色)','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('mod_invite','activity','邀请模块总开关(关闭后C端整体隐藏,场次配置保留)','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('mod_checkin','activity','签到模块总开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('mod_register','activity','注册模块总开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('mod_lottery','activity','抽奖模块总开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('mod_synthesis','activity','合成模块总开关','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ------------------------------------------------------------

INSERT INTO `admin_rule` (`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(220,'button','查看','nft/blindbox/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(220,'button','添加/编辑','nft/blindbox/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(220,'button','上架/下架','nft/blindbox/status','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(220,'button','奖池配置','nft/blindbox/prizes','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(220,'button','开盒记录','nft/blindbox/records','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(221,'button','查看','nft/roster/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(221,'button','生成名录','nft/roster/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(222,'button','查看','nft/whitelist/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(222,'button','导入/添加','nft/whitelist/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(224,'button','查看','nft/transfer/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(224,'button','单品开关','nft/transfer/peritem','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(224,'button','切换开关','nft/transfer/toggle','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(224,'button','撤销转赠','nft/transfer/revoke','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(225,'button','查看','nft/swap/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(256,'button','查看','nft/thirdparty/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(256,'button','保存渠道','nft/thirdparty/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(257,'button','查看','nft/agreement/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(257,'button','保存协议','nft/agreement/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 抽签发售页面追加：码管理按钮（挂现有 219 抽签发售）
INSERT INTO `admin_rule` (`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(219,'button','码管理','nft/raffle/codes','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(219,'button','手动发码','nft/raffle/grantcode','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(219,'button','作废码','nft/raffle/voidcode','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ------------------------------------------------------------
-- 五、框架 user 表业务扩展（BuildAdmin 内置 user 表补业务列，业务逻辑零改动）
-- ------------------------------------------------------------
-- 说明：正式后端复用 BuildAdmin 内置 user 表作为 C 端用户表，业务扩展列如下补齐。
-- createtime/updatetime 为 create_time/update_time 的生成列镜像（只读，自动同步）。
-- status 沿用框架 varchar(30)，业务侧以 '1'/'0' 存取（数字写入时 MySQL 自动转字符串），
--       初始化时需将框架种子的 'enable' 规范为 '1'。

ALTER TABLE `user`
  ADD COLUMN `real_name` varchar(50) NOT NULL DEFAULT '' COMMENT '实名姓名' AFTER `motto`,
  ADD COLUMN `idcard` varchar(30) NOT NULL DEFAULT '' COMMENT '身份证号' AFTER `real_name`,
  ADD COLUMN `invite_code` varchar(20) NOT NULL DEFAULT '' COMMENT '我的邀请码' AFTER `idcard`,
  ADD COLUMN `inviter_id` int unsigned NOT NULL DEFAULT 0 COMMENT '邀请人ID' AFTER `invite_code`,
  ADD COLUMN `balance` bigint NOT NULL DEFAULT 0 COMMENT '钱包余额(分)' AFTER `inviter_id`,
  ADD COLUMN `frozen` bigint NOT NULL DEFAULT 0 COMMENT '冻结金额(分)' AFTER `balance`,
  ADD COLUMN `total_income` bigint NOT NULL DEFAULT 0 COMMENT '累计收入(分)' AFTER `frozen`,
  ADD COLUMN `total_expense` bigint NOT NULL DEFAULT 0 COMMENT '累计支出(分)' AFTER `total_income`,
  ADD COLUMN `order_count` int unsigned NOT NULL DEFAULT 0 COMMENT '订单数' AFTER `total_expense`,
  ADD COLUMN `hold_count` int unsigned NOT NULL DEFAULT 0 COMMENT '持仓数' AFTER `order_count`,
  ADD COLUMN `tags` varchar(255) NOT NULL DEFAULT '' COMMENT '用户标签(逗号分隔)' AFTER `hold_count`,
  ADD COLUMN `createtime` bigint NULL DEFAULT NULL COMMENT '注册时间' AFTER `tags`,
  ADD COLUMN `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间' AFTER `createtime`;

UPDATE `user` SET status='1' WHERE status='enable';

-- ============================================================
-- 2026-11-12 增量：软删除列（回收站）
-- ============================================================
ALTER TABLE collection ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0 COMMENT '软删除时间';
ALTER TABLE category ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0;
ALTER TABLE collection ADD COLUMN IF NOT EXISTS series_id int unsigned NOT NULL DEFAULT 0 COMMENT '系列ID';
ALTER TABLE banner ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0;
ALTER TABLE notice ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0;
ALTER TABLE user ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0;
ALTER TABLE blindbox ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0;
ALTER TABLE raffle ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0;
ALTER TABLE lottery_activity ADD COLUMN IF NOT EXISTS deletetime bigint(16) unsigned NOT NULL DEFAULT 0;

-- 回收站菜单与按钮
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(250,'menu','回收站','nft/trash','nft/trash','fa fa-trash','tab','','/src/views/backend/nft/trash/index.vue',1,'none','软删除恢复中心',79,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());
SET @trashMenu = LAST_INSERT_ID();
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(@trashMenu,'button','查看','nft/trash/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@trashMenu,'button','恢复','nft/trash/restore','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@trashMenu,'button','彻底删除','nft/trash/purge','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','导出','nft/user/export','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','重置密码','nft/user/resetpwd','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','强制下线','nft/user/kick','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(242,'button','启停','nft/banner/status','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(220,'button','删除盲盒','nft/blindbox/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ============================================================
-- 2026-11-12 增量：藏品/用户 Excel 批量导入按钮权限
-- ============================================================
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(213,'button','批量导入','nft/collection/import','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(211,'button','批量导入','nft/user/import','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ============================================================
-- 2026-11-17 增量：实名审核(KYC) + 区块链管理
-- ============================================================
-- 用户实名认证表
CREATE TABLE IF NOT EXISTS `user_kyc` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `real_name` varchar(64) NOT NULL DEFAULT '' COMMENT '真实姓名',
  `idcard` varchar(32) NOT NULL DEFAULT '' COMMENT '身份证号',
  `idcard_front` varchar(255) NOT NULL DEFAULT '' COMMENT '身份证人像面',
  `idcard_back` varchar(255) NOT NULL DEFAULT '' COMMENT '身份证国徽面',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '0待审 1通过 2驳回',
  `source` tinyint NOT NULL DEFAULT 1 COMMENT '1用户提交 2后台补录',
  `audit_mode` varchar(16) NOT NULL DEFAULT '' COMMENT '审核方式 manual/auto/third',
  `audit_remark` varchar(255) NOT NULL DEFAULT '' COMMENT '审核备注/驳回理由',
  `audit_uid` bigint unsigned NOT NULL DEFAULT 0 COMMENT '审核管理员ID(0=系统自动)',
  `audit_time` bigint NOT NULL DEFAULT 0 COMMENT '审核时间',
  `createtime` bigint NOT NULL DEFAULT 0,
  `updatetime` bigint NOT NULL DEFAULT 0,
  `deletetime` bigint NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `status` (`status`),
  KEY `idcard` (`idcard`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户实名认证';

-- 区块链上链记录表
CREATE TABLE IF NOT EXISTS `chain_record` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `biz_type` varchar(24) NOT NULL DEFAULT '' COMMENT '业务类型 order/transfer/mint/synthesis/swap',
  `biz_id` bigint unsigned NOT NULL DEFAULT 0 COMMENT '业务单据ID',
  `chain` varchar(24) NOT NULL DEFAULT '' COMMENT '链标识',
  `address` varchar(64) NOT NULL DEFAULT '' COMMENT '用户钱包地址',
  `tx_hash` varchar(128) NOT NULL DEFAULT '' COMMENT '交易哈希',
  `block_no` bigint NOT NULL DEFAULT 0 COMMENT '区块高度',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '0待上链 1成功 2失败',
  `remark` varchar(255) NOT NULL DEFAULT '' COMMENT '备注',
  `createtime` bigint NOT NULL DEFAULT 0,
  `updatetime` bigint NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `biz` (`biz_type`,`biz_id`),
  KEY `status` (`status`),
  KEY `hash` (`tx_hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='区块链上链记录';

-- 实名/区块链运营参数
INSERT INTO `setting` (`name`,`group`,`title`,`value`,`createtime`,`updatetime`) VALUES
('kyc_mode','kyc','审核模式(manual=人工审核/auto=自动通过/third=第三方接口)','manual',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('kyc_check_dup','kyc','身份证占用查重(1=同一证件仅可绑定一个账号)','1',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('kyc_block_trade','kyc','未实名禁交易(1=下单/寄售/转赠需先实名)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('kyc_third_url','kyc','第三方实名接口地址(留空=转人工审核)','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('kyc_third_key','kyc','第三方实名接口密钥','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('chain_enabled','chain','上链开关(1=业务单据生成上链记录)','0',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('chain_name','chain','链名称(如:长安链/FabricBFT/BSN)','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('chain_net','chain','网络环境(main=主网/test=测试网)','test',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('chain_rpc','chain','节点 RPC 地址','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('chain_contract','chain','合约地址/链码名称','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('chain_scan','chain','区块链浏览器地址(记录页拼接哈希跳转)','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('chain_platform_wallet','chain','平台钱包地址','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 菜单：实名审核(业务管理) + 区块链管理(系统)
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(210,'menu','实名审核','nft/kyc','nft/kyc','','tab','','/src/views/backend/nft/kyc/index.vue',1,'none','实名认证审核(自动/手动/第三方)',89,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());
SET @kycMenu = LAST_INSERT_ID();
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(250,'menu','区块链管理','nft/chain','nft/chain','','tab','','/src/views/backend/nft/chain/index.vue',1,'none','链配置与上链记录',81,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());
SET @chainMenu = LAST_INSERT_ID();
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(@kycMenu,'button','查看','nft/kyc/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@kycMenu,'button','审核','nft/kyc/audit','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@kycMenu,'button','补录','nft/kyc/add','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@kycMenu,'button','导出','nft/kyc/export','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());
SET @chainMenu = LAST_INSERT_ID();
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(@chainMenu,'button','查看','nft/chain/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@chainMenu,'button','配置保存','nft/chain/config','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@chainMenu,'button','补录哈希','nft/chain/record','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@chainMenu,'button','重试','nft/chain/retry','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 实名审核设置按钮
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(364,'button','审核设置','nft/kyc/cfg','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ============================================================
-- 验证码中心：分场景独立开关（存 config 表，get_sys_config 可直接读取并自动清缓存）
-- 场景：后台登录 / C端登录 / C端注册 / 短信邮件验证码发送前
-- 形式：click=点选式(与后台登录共用 BuildAdmin 点选验证码) graphic=字符图形(4位数字)
-- ============================================================
INSERT INTO `config` (`name`,`group`,`title`,`tip`,`type`,`value`,`content`,`rule`,`extend`,`allow_del`,`weigh`) VALUES
('captcha_admin_login','captcha','后台管理员登录验证码','开启后管理员登录需先通过点选式验证码','switch','1','0:关闭,1:开启','','',0,0),
('captcha_user_login','captcha','C端会员登录验证码','开启后 C 端登录接口需携带验证码参数','switch','1','0:关闭,1:开启','','',0,0),
('captcha_user_register','captcha','C端会员注册验证码','开启后 C 端注册接口需携带验证码参数','switch','1','0:关闭,1:开启','','',0,0),
('captcha_ems_send','captcha','验证码短信/邮件前置验证','开启后发送短信/邮件验证码前需先通过点选式验证码','switch','1','0:关闭,1:开启','','',0,0),
('captcha_mode','captcha','验证码形式','click=点选式(点对文字) graphic=字符图形(4位数字)','radio','click','click:点选式,graphic:字符图形','','',0,0);

-- 菜单：验证码设置(系统)
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(250,'menu','验证码设置','nft/captcha','nft/captcha','','tab','','/src/views/backend/nft/captcha/index.vue',1,'none','分场景验证码独立开关配置',82,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());
SET @captchaMenu = LAST_INSERT_ID();
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(@captchaMenu,'button','查看','nft/captcha/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@captchaMenu,'button','保存配置','nft/captcha/cfg','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- ============================================================
-- C端首页装修：金刚区（不同 C 端客户端可按 platform 过滤各自的入口配置）
-- icon 为空时由 /api/nfthome/icon/{key} 按主题色动态渲染内置 SVG 图标
-- ============================================================
CREATE TABLE IF NOT EXISTS `home_kingkong` (
  `id` int unsigned NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `title` varchar(50) NOT NULL DEFAULT '' COMMENT '入口名称',
  `icon` varchar(255) NOT NULL DEFAULT '' COMMENT '自定义图标(附件URL,空=内置SVG)',
  `icon_key` varchar(50) NOT NULL DEFAULT 'market' COMMENT '内置图标键(market/transfer/invite/checkin/lottery/synthesis/blindbox/collection/profile)',
  `link_type` varchar(20) NOT NULL DEFAULT 'page' COMMENT '跳转类型:page=站内页面,url=外部链接,none=无',
  `link_value` varchar(255) NOT NULL DEFAULT '' COMMENT '页面标识或链接',
  `badge_type` varchar(20) NOT NULL DEFAULT 'none' COMMENT '角标:none=无,dot=红点,num=数字',
  `badge_value` int NOT NULL DEFAULT 0 COMMENT '角标数字(badge_type=num时)',
  `platform` varchar(20) NOT NULL DEFAULT 'all' COMMENT '适用端:all=全部,h5=网页端,mp=小程序,app=APP',
  `weigh` int NOT NULL DEFAULT 0 COMMENT '排序(越大越前)',
  `status` tinyint unsigned NOT NULL DEFAULT 1 COMMENT '状态:0=隐藏,1=显示',
  `createtime` bigint NULL DEFAULT NULL COMMENT '创建时间',
  `updatetime` bigint NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_status_plat` (`status`, `platform`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='C端首页金刚区';

INSERT INTO `home_kingkong` (`title`,`icon`,`icon_key`,`link_type`,`link_value`,`badge_type`,`badge_value`,`platform`,`weigh`,`status`,`createtime`,`updatetime`) VALUES
('市场','market','page','market','none','num',0,'all',90,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('转赠','transfer','page','transfer','none','num',0,'all',80,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('邀请','invite','page','invite','none','num',0,'all',70,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('签到','checkin','page','checkin','none','num',0,'all',60,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('抽奖','lottery','page','lottery','none','num',0,'all',50,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('合成','synthesis','page','synthesis','none','num',0,'all',40,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('盲盒','blindbox','page','blindbox','none','num',0,'all',30,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 金刚区样式与C端配色扩展（brand 组，随运营参数品牌卡/配色卡管理）
INSERT INTO `setting` (`name`,`group`,`title`,`value`,`createtime`,`updatetime`) VALUES
('site_bg_mode','brand','C端背景模式(light=亮色/dark=暗色/system=跟随系统)','light',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('site_accent','brand','C端辅色(空=主色派生)','',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
('kk_icon_shape','brand','金刚区图标样式(circle=圆形底板,squircle=圆角方形,plain=无底板)','squircle',UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 菜单：金刚区管理（运营组 240）
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(240,'menu','金刚区管理','nft/kingkong','nft/kingkong','fa fa-th-large','tab','','/src/views/backend/nft/kingkong/index.vue',1,'none','C端首页金刚区入口配置(支持多端 platform)',74,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());
SET @kkMenu = LAST_INSERT_ID();
INSERT INTO admin_rule (pid,type,title,name,path,icon,menu_type,url,component,keepalive,extend,remark,weigh,status,update_time,create_time) VALUES
(@kkMenu,'button','查看','nft/kingkong/index','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@kkMenu,'button','添加/编辑','nft/kingkong/save','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@kkMenu,'button','删除','nft/kingkong/del','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP()),
(@kkMenu,'button','显隐/排序/样式','nft/kingkong/status','','',NULL,'','',0,'none','',0,1,UNIX_TIMESTAMP(),UNIX_TIMESTAMP());

-- 常规管理并入系统配置分组（框架菜单在安装迁移中创建，导入本种子时统一归组）
UPDATE admin_rule SET title='系统配置', weigh=88 WHERE id=250 AND type='menu_dir';
UPDATE admin_rule SET pid=250, weigh=85 WHERE id=45;
UPDATE admin_rule SET pid=250, weigh=84 WHERE id=48;
UPDATE admin_rule SET pid=250, weigh=83 WHERE id=52;
DELETE FROM admin_rule WHERE id=44 AND title='常规管理';

-- 后台整套风格(default=科技蓝毛玻璃 / buildadmin=照搬官方悬浮卡片 / minimal=极简现代)
INSERT INTO `setting` (`name`,`group`,`title`,`value`,`createtime`,`updatetime`)
SELECT 'admin_style','brand','后台整套风格(default/buildadmin/minimal)','default',UNIX_TIMESTAMP(),UNIX_TIMESTAMP()
WHERE NOT EXISTS (SELECT 1 FROM `setting` WHERE `name`='admin_style');
