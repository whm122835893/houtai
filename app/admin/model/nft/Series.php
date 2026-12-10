<?php

namespace app\admin\model\nft;

use think\Model;

/**
 * 藏品系列模型
 */
class Series extends Model
{
    protected $autoWriteTimestamp = true;
    protected $createTime = 'createtime';
    protected $updateTime = 'updatetime';
    protected $name = 'series';
}
