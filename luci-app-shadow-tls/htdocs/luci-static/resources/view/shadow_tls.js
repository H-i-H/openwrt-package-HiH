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
        return uci.load('shadow-tls');
    },

    render: function() {
        var self = this;
        var m, s, o;
        var container = E('div', { 'class': 'cbi-page' });

        container.appendChild(E('h2', { 'class': 'cbi-title' }, 'Shadow-TLS 代理'));
        container.appendChild(E('p', { 'class': 'cbi-descr' }, 'TLS 流量伪装代理'));
        // 无 Web 界面

        var ctrlDiv = E('div', { 'style': 'margin-bottom: 16px; display: flex; gap: 8px; flex-wrap: wrap' });
        [['start', '启动', 'action'], ['stop', '停止', 'negative'], ['restart', '重启', 'apply']].forEach(function(item) {
            var action = item[0], label = item[1], cls = item[2];
            ctrlDiv.appendChild(E('button', {
                'class': 'btn cbi-button cbi-button-' + cls,
                'click': ui.createHandlerFn(self, function() {
                    return callService(action).then(function() {
                        ui.addNotification(null, E('p', {}, '已' + label + ' Shadow-TLS 代理'), 'info');
                    }).catch(function(e) {
                        ui.addNotification(null, E('p', {}, '操作失败: ' + e), 'warning');
                    });
                })
            }, label));
        });
        container.appendChild(ctrlDiv);

        m = new form.Map('shadow-tls', '基本设置', '修改后点击"保存 & 应用"生效');
        s = m.section(form.NamedSection, 'main', 'shadow_tls');
        s.anonymous = false;
        s.addremove = false;
        o = s.option(form.Value, 'listen_addr', '监听地址');
        o = s.option(form.Value, 'listen_port', '监听端口');
        o.datatype = 'port';
        o = s.option(form.Value, 'server_addr', '服务器地址');
        o = s.option(form.Value, 'server_port', '服务器端口');
        o.datatype = 'port';
        o = s.option(form.Value, 'password', '密码');
        o.password = true;
        o = s.option(form.Value, 'mode', '模式');
        o.widget = 'select';
        o.value('client', '客户端');
        o.value('server', '服务端');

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
