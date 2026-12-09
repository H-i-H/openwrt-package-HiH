'use strict';
'require view';
'require fs';
'require ui';
'require poll';

return view.extend({
    load: function() {
        return Promise.all([
            fs.exec('/sbin/sysctl', ['-n', 'net.ipv4.tcp_congestion_control']).catch(function() { return 'unknown'; }),
            fs.exec('/sbin/sysctl', ['-n', 'net.ipv4.tcp_available_congestion_control']).catch(function() { return 'bbr cubic reno'; }),
            fs.read('/proc/sys/net/ipv4/tcp_congestion_control').catch(function() { return 'bbr'; })
        ]);
    },

    render: function(data) {
        var self = this;
        var current = (data[2] || 'bbr').trim();
        var available = (data[1] || 'bbr cubic reno').trim().split(/\s+/);

        var container = E('div', { 'class': 'cbi-page' });

        container.appendChild(E('h2', { 'class': 'cbi-title' }, 'TCP 拥塞控制'));
        container.appendChild(E('p', { 'class': 'cbi-descr' },
            '选择 TCP 拥塞控制算法。BBR 适合高延迟/丢包环境，cubic 是 Linux 默认，reno 最保守。'));

        // 当前状态
        var statusDiv = E('div', {
            'style': 'margin-bottom: 20px; padding: 14px 18px; border-radius: 6px; background: #e6f7ff; border: 1px solid #91d5ff; font-size: 15px'
        });
        statusDiv.appendChild(E('span', { 'style': 'font-weight: bold' }, '当前算法：'));
        statusDiv.appendChild(E('span', {
            'style': 'font-size: 20px; font-weight: bold; color: #1890ff; margin-left: 8px'
        }, current));
        container.appendChild(statusDiv);

        // 算法选择
        var algoDiv = E('div', { 'style': 'margin-bottom: 20px' });
        var algos = [
            { name: 'bbr',   desc: 'Google BBR：高带宽/高延迟环境最优',       icon: '\u{1f680}' },
            { name: 'cubic', desc: 'Linux 默认：均衡型，通用场景',              icon: '\u{1f3af}' },
            { name: 'reno',  desc: '传统算法：最保守，兼容性最好',              icon: '\u{1f6e1}' }
        ];

        algos.forEach(function(algo) {
            var isActive = current === algo.name;
            var card = E('div', {
                'style': 'padding: 16px; margin-bottom: 10px; border-radius: 8px; cursor: pointer; transition: all 0.2s;' +
                    'border: 2px solid ' + (isActive ? '#1890ff' : '#d9d9d9') + ';' +
                    'background: ' + (isActive ? '#e6f7ff' : '#fafafa') + ';' +
                    (isActive ? 'box-shadow: 0 2px 8px rgba(24,144,255,0.15);' : ''),
                'click': ui.createHandlerFn(self, function() {
                    return fs.exec('/sbin/sysctl', ['-w', 'net.ipv4.tcp_congestion_control=' + algo.name]).then(function() {
                        // 写入 /etc/sysctl.conf 持久化
                        return fs.exec('/bin/sh', ['-c',
                            'grep -q "tcp_congestion_control" /etc/sysctl.conf 2>/dev/null && ' +
                            'sed -i "s/net.ipv4.tcp_congestion_control.*/net.ipv4.tcp_congestion_control = ' + algo.name + "/ /etc/sysctl.conf || " +
                            'echo "net.ipv4.tcp_congestion_control = ' + algo.name + '" >> /etc/sysctl.conf'
                        ]).then(function() {
                            ui.addNotification(null, E('p', {}, '已切换到 ' + algo.name + '，立即生效'), 'info');
                            setTimeout(function() { window.location.reload(); }, 800);
                        });
                    }).catch(function(e) {
                        ui.addNotification(null, E('p', {}, '切换失败: ' + e), 'warning');
                    });
                })
            });

            card.appendChild(E('div', { 'style': 'display: flex; align-items: center; gap: 12px' }, [
                E('span', { 'style': 'font-size: 28px' }, algo.icon),
                E('div', { 'style': 'flex: 1' }, [
                    E('div', { 'style': 'font-size: 16px; font-weight: bold; margin-bottom: 4px' },
                        algo.name.toUpperCase() + (isActive ? ' \u2713' : '')),
                    E('div', { 'style': 'font-size: 13px; color: #666' }, algo.desc)
                ]),
                E('button', {
                    'class': 'btn cbi-button cbi-button-' + (isActive ? 'positive' : 'action'),
                    'style': 'min-width: 70px'
                }, isActive ? '使用中' : '切换')
            ]));
            algoDiv.appendChild(card);
        });
        container.appendChild(algoDiv);

        // 可用算法信息
        container.appendChild(E('div', {
            'style': 'padding: 12px; background: #f5f5f5; border-radius: 4px; font-family: monospace; font-size: 12px; color: #666'
        }, [
            E('div', {}, '当前可用算法: ' + available.join(', ')),
            E('div', {}, '持久化配置: /etc/sysctl.conf → net.ipv4.tcp_congestion_control'),
            E('div', {}, '命令行: sysctl -w net.ipv4.tcp_congestion_control=bbr')
        ]));

        return container;
    },

    handleSaveApply: null,
    handleSave: null,
    handleReset: null
});
