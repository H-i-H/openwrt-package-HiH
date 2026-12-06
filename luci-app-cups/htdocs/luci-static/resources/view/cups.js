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
        return uci.load('cups');
    },

    render: function() {
        var self = this;
        var m, s, o;
        var container = E('div', { 'class': 'cbi-page' });

        container.appendChild(E('h2', { 'class': 'cbi-title' }, 'CUPS 网络打印'));
        container.appendChild(E('p', { 'class': 'cbi-descr' }, '网络打印服务'));
        container.appendChild(E('div', { 'style': 'margin-bottom: 12px' },
            E('a', {
                'class': 'btn cbi-button cbi-button-action',
                'href': 'http://' + window.location.hostname + ':631',
                'target': '_blank'
            }, '打开 Web 管理界面 (:631)')
        ));

        var ctrlDiv = E('div', { 'style': 'margin-bottom: 16px; display: flex; gap: 8px; flex-wrap: wrap' });
        [['start', '启动', 'action'], ['stop', '停止', 'negative'], ['restart', '重启', 'apply']].forEach(function(item) {
            var action = item[0], label = item[1], cls = item[2];
            ctrlDiv.appendChild(E('button', {
                'class': 'btn cbi-button cbi-button-' + cls,
                'click': ui.createHandlerFn(self, function() {
                    return callService(action).then(function() {
                        ui.addNotification(null, E('p', {}, '已' + label + ' CUPS 网络打印'), 'info');
                    }).catch(function(e) {
                        ui.addNotification(null, E('p', {}, '操作失败: ' + e), 'warning');
                    });
                })
            }, label));
        });
        container.appendChild(ctrlDiv);

        m = new form.Map('cups', '基本设置', '修改后点击"保存 & 应用"生效');
        s = m.section(form.NamedSection, 'main', 'cups');
        s.anonymous = false;
        s.addremove = false;
        o = s.option(form.Value, 'listen_addr', '监听地址');
        o = s.option(form.Value, 'listen_port', '监听端口');
        o.datatype = 'port';
        o = s.option(form.Value, 'browse', '允许网络发现');
        o.widget = 'select';
        o.value('0', '关闭');
        o.value('1', '开启');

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
