<?php

namespace app\admin\validate\nft;

use think\Validate;

/**
 * 藏品系列验证器
 */
class Series extends Validate
{
    protected $failException = true;

    protected $rule = [
        'name' => 'require|max:50',
    ];

    protected $message = [
        'name.require' => '系列名称不能为空',
        'name.max'     => '系列名称不能超过 50 个字符',
    ];

    protected $scene = [
        'add'  => ['name'],
        'edit' => ['name'],
    ];
}
