'use strict';
'require view';
'require uci';
'require rpc';
'require ui';
'require form';

var callService = rpc.declare({
    object: 'service',
    method: 'start',
    params: ['name'],
    expect: { result: true }
});

return view.extend({
    load: function() {
        return uci.load('rustdesk-server');
    },

    render: function() {
        var self = this;
        var m, s, o;
        var container = E('div', { 'class': 'cbi-page' });

        container.appendChild(E('h2', { 'class': 'cbi-title' }, 'RustDesk 远程桌面'));
        container.appendChild(E('p', { 'class': 'cbi-descr' }, '远程桌面服务端'));
        // 无 Web 界面

        var ctrlDiv = E('div', { 'style': 'margin-bottom: 16px; display: flex; gap: 8px; flex-wrap: wrap' });
        [['start', '启动', 'action'], ['stop', '停止', 'negative'], ['restart', '重启', 'apply']].forEach(function(item) {
            var action = item[0], label = item[1], cls = item[2];
            ctrlDiv.appendChild(E('button', {
                'class': 'btn cbi-button cbi-button-' + cls,
                'click': ui.createHandlerFn(self, function() {
                    return callService(action).then(function() {
                        ui.addNotification(null, E('p', {}, '已' + label + ' RustDesk 远程桌面'), 'info');
                    }).catch(function(e) {
                        ui.addNotification(null, E('p', {}, '操作失败: ' + e), 'warning');
                    });
                })
            }, label));
        });
        container.appendChild(ctrlDiv);

        m = new form.Map('rustdesk-server', '基本设置', '修改后点击"保存 & 应用"生效');
        s = m.section(form.NamedSection, 'main', 'rustdesk');
        s.anonymous = false;
        s.addremove = false;
        o = s.option(form.Value, 'hbbs_port', 'HBBS 端口');
        o.datatype = 'port';
        o = s.option(form.Value, 'hbbr_port', 'HBBR 端口');
        o.datatype = 'port';
        o = s.option(form.Value, 'nat_type', 'NAT 穿透');
        o.widget = 'select';
        o.value('0', '关闭');
        o.value('1', '开启');
        o = s.option(form.Value, 'key', '公钥（自动）');
        o.password = true;

        container.appendChild(m.render());
        return container;
    },

    handleSaveApply: function(ev, mode) {
        return this.handleSave(ev).then(function() {
            return callService('restart');
        }).then(function() {
            window.location.reload();
        });
    },
});
