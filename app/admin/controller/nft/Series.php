<?php

namespace app\admin\controller\nft;

use Throwable;
use app\common\controller\Backend;
use app\admin\model\nft\Series as SeriesModel;
use app\admin\model\nft\Collection as CollectionModel;
use app\admin\model\nft\OperLog;

/**
 * 藏品系列管理
 */
class Series extends Backend
{
    protected object $model;

    public function initialize(): void
    {
        parent::initialize();
        $this->model = new SeriesModel();
    }

    /**
     * 系列列表（附藏品计数）
     */
    public function index(): void
    {
        $limit = $this->request->get('limit/d', 10);
        $page  = $this->request->get('page/d', 1);

        $total = $this->model->where('deletetime', 0)->count();
        $list  = $this->model
            ->where('deletetime', 0)
            ->field(['id', 'name', 'weigh', 'status', 'createtime'])
            ->order('weigh', 'desc')
            ->order('id', 'desc')
            ->page($page, $limit)
            ->select();

        // 附藏品计数
        $ids = array_column($list->toArray(), 'id');
        $countMap = $ids ? CollectionModel::where('series_id', 'in', $ids)->group('series_id')->column('COUNT(*)', 'series_id') : [];
        foreach ($list as $row) {
            $row->count_collection = (int) ($countMap[$row->id] ?? 0);
        }

        $this->success('', ['list' => $list, 'total' => $total]);
    }

    /**
     * 新增系列
     */
    public function add(): void
    {
        if ($this->request->isPost()) {
            $data = $this->request->only(['name', 'weigh', 'status'], 'post');
            try {
                validate(\app\admin\validate\nft\Series::class)->scene('add')->check($data);
            } catch (Throwable $e) {
                $this->error($e->getMessage());
            }
            $data['weigh'] = (int) ($data['weigh'] ?? 0);
            $data['status'] = (int) ($data['status'] ?? 1);
            $this->model->save($data);
            OperLog::record('系列管理', '添加', '系列#' . $this->model->id, $data['name']);
            $this->success();
        }
        $this->success('', []);
    }

    /**
     * 编辑系列
     */
    public function edit(): void
    {
        $id  = $this->request->param('id/d', 0);
        $row = $this->model->find($id);
        if (!$row) {
            $this->error(__('Record not found'));
        }
        if ($this->request->isPost()) {
            $data = $this->request->only(['name', 'weigh', 'status'], 'post');
            try {
                validate(\app\admin\validate\nft\Series::class)->scene('edit')->check($data);
            } catch (Throwable $e) {
                $this->error($e->getMessage());
            }
            $data['weigh']  = (int) ($data['weigh'] ?? 0);
            $data['status'] = (int) ($data['status'] ?? 1);
            $row->save($data);
            OperLog::record('系列管理', '编辑', '系列#' . $id, $data['name']);
            $this->success();
        }
        $this->success('', ['row' => $row]);
    }

    /**
     * 删除（引用校验）
     */
    public function del(): void
    {
        $ids = $this->request->param('ids/a', []);
        if (!$ids) {
            $this->error(__('Parameter %s can not be empty', ['ids']));
        }
        $refCount = CollectionModel::where('series_id', 'in', $ids)->count();
        if ($refCount > 0) {
            $this->error('该系列下有 ' . $refCount . ' 个藏品，不能删除');
        }
        $count = $this->model->where('id', 'in', $ids)->update(['deletetime' => time()]);
        OperLog::record('系列管理', '删除', '系列#' . implode(',', $ids), '共删除 ' . $count . ' 条');
        $this->success();
    }
}
