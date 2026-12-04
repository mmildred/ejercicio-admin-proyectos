package com.mx.cbtis.gestor.config;

import java.io.IOException;
import java.util.UUID;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.stereotype.Component;

/**
 * Filtro de observabilidad y trazabilidad distribuida (Correlation ID).
 * Asigna o propaga el encabezado X-Correlation-Id en cada solicitud HTTP
 * y registra métricas estructuradas de latencia por petición.
 */
@Component
public class CorrelationIdFilter implements Filter {

	public static final String CORRELATION_HEADER = "X-Correlation-Id";
	private static final Logger LOGGER = LoggerFactory.getLogger(CorrelationIdFilter.class);

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest httpReq = (HttpServletRequest) request;
		HttpServletResponse httpRes = (HttpServletResponse) response;
		String correlationId = httpReq.getHeader(CORRELATION_HEADER);
		if (correlationId == null || correlationId.isBlank()) {
			correlationId = UUID.randomUUID().toString();
		}
		MDC.put("correlationId", correlationId);
		httpRes.setHeader(CORRELATION_HEADER, correlationId);
		long start = System.currentTimeMillis();
		try {
			chain.doFilter(request, response);
		} finally {
			long durationMs = System.currentTimeMillis() - start;
			LOGGER.info("traceId={} service=backend method={} uri={} status={} durationMs={}",
					correlationId, httpReq.getMethod(), httpReq.getRequestURI(), httpRes.getStatus(), durationMs);
			MDC.remove("correlationId");
		}
	}
}
